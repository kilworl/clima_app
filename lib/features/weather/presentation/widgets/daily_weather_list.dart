import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../common/providers.dart';

import '../../data/models/weather_day.dart';

class DailyWeatherList extends ConsumerWidget {
  final List<WeatherDay> days;

  const DailyWeatherList({super.key, required this.days});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (days.isEmpty) {
      return const SizedBox.shrink();
    }

    final localeCode = Localizations.localeOf(context).languageCode;
    final mode = ref.watch(themeModeProvider);
    final isDay = mode == 'day';
    final isNight = mode == 'night';
    final cardColor = isDay ? Colors.white : (isNight ? Colors.black : const Color(0xFF1E3C72));
    final primary = isDay ? Colors.black : Colors.white;
    final secondary = isDay ? Colors.black54 : Colors.white70;
    final circleBg = isDay ? Colors.blue.shade50 : const Color(0x33FFFFFF);
    final iconColor = primary;

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final dateLabel = DateFormat.yMMMd(localeCode).format(day.date);

        final desc = (day.icon ?? day.description).toLowerCase();
        IconData icon = Icons.cloud;
        if (desc.contains('clear') || desc.contains('sun')) {
          icon = Icons.wb_sunny;
        } else if (desc.contains('partly') || desc.contains('cloudy')) {
          icon = Icons.cloud_queue;
        } else if (desc.contains('storm') || desc.contains('thunder')) {
          icon = Icons.thunderstorm;
        } else if (desc.contains('rain')) {
          icon = Icons.grain;
        } else if (desc.contains('snow')) {
          icon = Icons.ac_unit;
        }

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 280 + index * 60),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * 8),
                child: child,
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  // Icono en círculo
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: circleBg,
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 12),

                  // Fecha + descripción
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          day.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: secondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Temperaturas
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${day.temp.toStringAsFixed(1)}°C',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Max ${day.tempMax.toStringAsFixed(0)}° / Min ${day.tempMin.toStringAsFixed(0)}°',
                        style: TextStyle(
                          fontSize: 11,
                          color: secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
