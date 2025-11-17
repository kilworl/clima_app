import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../common/providers.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/daily_weather_list.dart';
import '../widgets/event_item.dart';
import '../../data/models/weather_day.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/app_config.dart';

const _primaryTop = Color(0xFF0B234A);
const _primaryBottom = Color(0xFF214B8C);

class WeatherHomePage extends ConsumerStatefulWidget {
  const WeatherHomePage({super.key});

  @override
  ConsumerState<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends ConsumerState<WeatherHomePage> {
  late final TextEditingController _locationController;
  Timer? _debounce;

  Future<void> _useCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.locationServiceDisabled)),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.locationPermissionDenied)),
          );
        }
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Permiso de ubicación denegado permanentemente.\n'
                'Ve a Ajustes > Aplicaciones > [tu app] > Permisos > Ubicación.',
              ),
            ),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      ).timeout(
        const Duration(seconds: 6),
        onTimeout: () async {
          final last = await Geolocator.getLastKnownPosition();
          if (last != null) return last;
          throw TimeoutException('Timeout al obtener ubicación');
        },
      );

      final value = '${position.latitude},${position.longitude}';

      ref.read(locationProvider.notifier).setLocation(value);
      _locationController.text = value;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ubicación establecida: $value')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo obtener la ubicación: $e')),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final initialLocation = ref.read(locationProvider);
    _locationController = TextEditingController(text: initialLocation);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _locationController.dispose();
    super.dispose();
  }

  void _updateLocation() {
    final value = _locationController.text.trim();
    if (value.isNotEmpty) {
      ref.read(locationProvider.notifier).setLocation(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final daysAsync = ref.watch(last5DaysProvider);
    final eventsAsync = ref.watch(weatherEventsProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final config = ref.watch(appConfigProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDay = themeMode == 'day';
    final isNight = themeMode == 'night';
    final topColor = isDay ? Colors.white : (isNight ? Colors.black : _primaryTop);
    final bottomColor = isDay ? Colors.white : (isNight ? Colors.black : _primaryBottom);
    final sectionTop = isDay ? Colors.white : (isNight ? Colors.black : const Color(0xFF1E3C72));
    final sectionBottom = isDay ? Colors.white : (isNight ? Colors.black : const Color(0xFF2A5298));
    final textOnBg = isDay ? Colors.black : Colors.white;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [topColor, bottomColor],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        iconTheme: IconThemeData(color: textOnBg),
        titleTextStyle: TextStyle(
          color: textOnBg,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        title: Text(
          '${context.appTitle}${config.environment == 'dev' ? ' (Dev)' : ''}',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.star_border),
            tooltip: 'Favoritos',
            onPressed: () {
              Navigator.pushNamed(context, '/favorites');
            },
          ),

          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            tooltip: 'Idioma',
            onSelected: (code) {
              ref.read(appLocaleProvider.notifier).setLocale(code);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'es', child: Text('Español')),
              PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.brightness_6),
            tooltip: 'Tema',
            onSelected: (mode) {
              ref.read(themeModeProvider.notifier).setMode(mode);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'default', child: Text('Predeterminado')),
              PopupMenuItem(value: 'day', child: Text('Modo día')),
              PopupMenuItem(value: 'night', child: Text('Modo noche')),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [topColor, bottomColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            if (!isOnline)
              Container(
                width: double.infinity,
                color: Colors.red.shade700,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(
                  context.networkError,
                  style: const TextStyle(color: Colors.white),
                ),
              ),

            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [topColor, bottomColor],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // BUSCADOR
                    Container(
                      decoration: BoxDecoration(
                        color: isDay ? Colors.black.withOpacity(0.06) : Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: isDay ? Colors.black12 : Colors.white24),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: TextField(
                        controller: _locationController,
                        style: TextStyle(color: isDay ? Colors.black : Colors.white),
                        decoration: InputDecoration(
                          icon: Icon(
                            Icons.location_on_outlined,
                            color: isDay ? Colors.black : Colors.white,
                          ),
                          labelText: context.searchHint,
                          labelStyle: TextStyle(
                            color: isDay ? Colors.black.withOpacity(0.8) : Colors.white.withOpacity(0.8),
                          ),
                          border: InputBorder.none,
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.my_location,
                                  color: isDay ? Colors.black : Colors.white,
                                ),
                                tooltip: context.currentLocation,
                                onPressed: _useCurrentLocation,
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.search,
                                  color: isDay ? Colors.black : Colors.white,
                                ),
                                tooltip: context.searchHint,
                                onPressed: _updateLocation,
                              ),
                            ],
                          ),
                        ),
                        onChanged: (value) {
                          _debounce?.cancel();
                          _debounce = Timer(
                            const Duration(milliseconds: 600),
                            _updateLocation,
                          );
                        },
                        onSubmitted: (_) => _updateLocation(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // CONTENIDO PRINCIPAL
                    daysAsync.when(
                      data: (days) {
                        if (days.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: Center(
                              child: Text(
                                context.locationNotFound,
                                style: TextStyle(color: textOnBg),
                              ),
                            ),
                          );
                        }

                        final today = days.first;
                        final now = DateFormat.Hm(
                          Localizations.localeOf(context).toString(),
                        ).format(DateTime.now());

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // HEADER LUGAR + DESCRIPCIÓN + HORA
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 6,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _locationController.text.isEmpty
                                        ? 'Ubicación actual'
                                        : _locationController.text,
                                    style: TextStyle(
                                      color: textOnBg,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    today.description,
                                    style: TextStyle(
                                      color: isDay ? Colors.black.withOpacity(0.86) : Colors.white.withOpacity(0.86),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    now,
                                    style: TextStyle(
                                      color: isDay ? Colors.black.withOpacity(0.6) : Colors.white.withOpacity(0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            CurrentWeatherCard(day: today),

                            const SizedBox(height: 6),
                            _PrecipitationLegend(labelColor: textOnBg),
                            const SizedBox(height: 14),

                            Text(
                              context.weatherDetails,
                              style: TextStyle(
                                color: textOnBg,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _TodayDetailsRow(days: days, isDay: isDay, textColor: textOnBg),

                            const SizedBox(height: 20),

                            // HOJA BLANCA INFERIOR
                            Container(
                              decoration: BoxDecoration(
                                color: isDay ? Colors.white : (isNight ? Colors.black : const Color(0xFF0B234A)),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(28),
                                  topRight: Radius.circular(28),
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 18,
                                    offset: Offset(0, -4),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                20,
                                16,
                                24,
                              ),
                              child: DefaultTabController(
                                length: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TabBar(
                                      labelColor: textOnBg,
                                      unselectedLabelColor: isDay ? Colors.black54 : Colors.white70,
                                      indicatorColor: textOnBg,
                                      tabs: [
                                        Tab(text: '${context.dailyForecast} + ${context.l10n.translate('events')}'),
                                        Tab(text: context.l10n.translate('map')),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      height: 520,
                                      child: TabBarView(
                                        children: [
                                          SingleChildScrollView(
                                            padding: const EdgeInsets.only(bottom: 8),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        sectionTop,
                                                        sectionBottom,
                                                      ],
                                                      begin: Alignment.topCenter,
                                                      end: Alignment.bottomCenter,
                                                    ),
                                                    borderRadius: BorderRadius.circular(16),
                                                  ),
                                                  padding: const EdgeInsets.all(12),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        context.dailyForecast,
                                                        style: TextStyle(
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 16,
                                                          color: textOnBg,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      DailyWeatherList(days: days),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(height: 24),
                                                Container(
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        sectionTop,
                                                        sectionBottom,
                                                      ],
                                                      begin: Alignment.topCenter,
                                                      end: Alignment.bottomCenter,
                                                    ),
                                                    borderRadius: BorderRadius.all(
                                                      Radius.circular(16),
                                                    ),
                                                  ),
                                                  padding: const EdgeInsets.all(12),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        context.l10n.translate('events'),
                                                        style: TextStyle(
                                                          fontWeight: FontWeight.bold,
                                                          color: textOnBg,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      eventsAsync.when(
                                                        data: (events) {
                                                          if (events.isEmpty) {
                                                            return Text(
                                                              'No hay eventos recientes para esta ubicación',
                                                              style: TextStyle(
                                                                color: textOnBg,
                                                              ),
                                                            );
                                                          }
                                                          return ListView.builder(
                                                            shrinkWrap: true,
                                                            physics: const NeverScrollableScrollPhysics(),
                                                            itemCount: events.length,
                                                            itemBuilder: (context, index) {
                                                              final event = events[index];
                                                              return EventItem(
                                                                event: event,
                                                                onTap: () {
                                                                  Navigator.pushNamed(
                                                                    context,
                                                                    '/event-detail',
                                                                    arguments: event,
                                                                  );
                                                                },
                                                              );
                                                            },
                                                          );
                                                        },
                                                        loading: () => Shimmer.fromColors(
                                                          baseColor: Colors.grey.shade300,
                                                          highlightColor: Colors.grey.shade100,
                                                          child: Column(
                                                            children: List.generate(
                                                              3,
                                                              (i) => Container(
                                                                height: 64,
                                                                margin: const EdgeInsets.symmetric(
                                                                  horizontal: 8,
                                                                  vertical: 6,
                                                                ),
                                                                decoration: BoxDecoration(
                                                                  color: Colors.white,
                                                                  borderRadius: BorderRadius.circular(12),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        error: (e, _) {
                                                          final msg = e.toString();
                                                          if (msg.contains('429')) {
                                                            return const Text(
                                                              'Se alcanzó el límite diario de la API.\n'
                                                              'Intenta con otra API key o más tarde.',
                                                              style: TextStyle(
                                                                color: Colors.white,
                                                              ),
                                                            );
                                                          }
                                                          return Text(
                                                            isOnline ? context.unknownError : context.networkError,
                                                            style: TextStyle(color: textOnBg),
                                                          );
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Builder(
                                            builder: (context) {
                                              final coordsAsync = ref.watch(coordinatesProvider);
                                              return coordsAsync.when(
                                                data: (coord) {
                                                  if (coord == null) {
                                                    return Center(
                                                      child: Text(
                                                        context.locationNotFound,
                                                        style: const TextStyle(color: Colors.white),
                                                      ),
                                                    );
                                                  }
                                                  return FlutterMap(
                                                    options: MapOptions(
                                                      initialCenter: coord,
                                                      initialZoom: 12,
                                                    ),
                                                    children: [
                                                      TileLayer(
                                                        urlTemplate: isNight
                                                            ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png'
                                                            : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                                        subdomains: isNight ? const ['a', 'b', 'c'] : const <String>[],
                                                        userAgentPackageName: 'clima_app',
                                                      ),
                                                      MarkerLayer(
                                                        markers: [
                                                          Marker(
                                                            point: coord,
                                                            width: 40,
                                                            height: 40,
                                                            child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  );
                                                },
                                                loading: () => const Center(child: CircularProgressIndicator()),
                                                error: (_, __) => Center(
                                                  child: Text(
                                                    context.locationNotFound,
                                                    style: const TextStyle(color: Colors.white),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                      loading: () => Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Column(
                          children: [
                            Container(
                              height: 150,
                              margin: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            ...List.generate(
                              5,
                              (i) => Container(
                                height: 64,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      error: (e, _) {
                        final msg = e.toString();
                        if (msg.contains('429')) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Se alcanzó el límite diario de la API de clima.\nIntenta más tarde.',
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        }
                        return Text(
                          isOnline
                              ? context.unknownError
                              : context.networkError,
                          style: const TextStyle(color: Colors.white),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Leyenda lluvia / nieve / hielo / mixto.
class _PrecipitationLegend extends StatelessWidget {
  final Color labelColor;
  const _PrecipitationLegend({required this.labelColor});

  Widget _item(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: labelColor)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        _item(Colors.lightBlueAccent, context.getWeatherCondition('rain')),
        _item(Colors.indigoAccent, context.getWeatherCondition('snow')),
        _item(Colors.cyanAccent, context.getWeatherCondition('ice')),
        _item(Colors.purpleAccent, context.getWeatherCondition('mixed')),
      ],
    );
  }
}

/// Tarjetas pequeñas tipo “Detalles de hoy”.
class _TodayDetailsRow extends StatelessWidget {
  final List<WeatherDay> days;
  final bool isDay;
  final Color textColor;

  const _TodayDetailsRow({required this.days, required this.isDay, required this.textColor});

  @override
  Widget build(BuildContext context) {
    final today = days.isNotEmpty ? days[0] : null;
    final tomorrow = days.length > 1 ? days[1] : null;
    final third = days.length > 2 ? days[2] : null;

    Widget buildCard(String title, WeatherDay? d) {
      if (d == null) return const SizedBox.shrink();
      return Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDay ? Colors.black.withOpacity(0.06) : Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDay ? Colors.black12 : Colors.white24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDay ? Colors.black.withOpacity(0.9) : Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${d.temp.toStringAsFixed(0)}°C',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${context.feelsLike} ${d.feelsLike?.toStringAsFixed(0) ?? '-'}°C',
                style: TextStyle(
                  fontSize: 11,
                  color: isDay ? Colors.black.withOpacity(0.85) : Colors.white.withOpacity(0.85),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        buildCard(context.l10n.translate('afternoon'), today),
        buildCard(context.l10n.translate('tomorrow'), tomorrow),
        buildCard(context.l10n.translate('nextDay'), third),
      ],
    );
  }
}
