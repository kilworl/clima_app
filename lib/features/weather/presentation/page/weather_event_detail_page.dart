import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../weather/data/models/weather_event.dart';
import '../../../favorites/providers/favorites_providers.dart';
import '../../../../core/l10n/app_localizations.dart';

const _primaryTop = Color(0xFF0B234A);
const _primaryBottom = Color(0xFF214B8C);

class WeatherEventDetailPage extends ConsumerWidget {
  const WeatherEventDetailPage({super.key});

  Color _severityColor(String? severity) {
    if (severity == null) return Colors.blueAccent;
    final s = severity.toLowerCase();
    if (s.contains('high') || s.contains('severe') || s.contains('alta')) {
      return Colors.redAccent;
    }
    if (s.contains('moderate') || s.contains('media')) {
      return Colors.orangeAccent;
    }
    return Colors.blueAccent;
  }

  IconData _eventIcon(String type) {
    final t = type.toLowerCase();
    if (t.contains('storm') || t.contains('tormenta')) return Icons.bolt;
    if (t.contains('rain') || t.contains('lluvia')) return Icons.water_drop;
    if (t.contains('wind') || t.contains('viento')) return Icons.air;
    if (t.contains('snow') || t.contains('nieve')) return Icons.ac_unit;
    return Icons.warning_amber_rounded;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = ModalRoute.of(context)!.settings.arguments;
    final event = args as WeatherEvent;

    final favorites = ref.watch(favoriteEventsProvider);
    final isFav = favorites.contains(event.id);

    final severityColor = _severityColor(event.severity);
    final icon = _eventIcon(event.type);

    return Scaffold(
      backgroundColor: _primaryBottom,
      appBar: AppBar(
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryTop, _primaryBottom],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        title: Hero(
          tag: event.id,
          child: Text(
            event.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.star : Icons.star_border,
              color: isFav ? Colors.amber : Colors.white,
            ),
            onPressed: () {
              ref
                  .read(favoriteEventsProvider.notifier)
                  .toggleFavorite(event.id);
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_primaryTop, _primaryBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icono + severidad
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              severityColor.withOpacity(0.2),
                              severityColor.withOpacity(0.5),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Icon(icon, size: 30, color: severityColor),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.type,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: severityColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                event.severity ??
                                    context.l10n.translate('event.noSeverity'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: severityColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Divider(),

                  // Fechas
                  const SizedBox(height: 8),
                  Text(
                    '${context.l10n.translate('event.start')}:',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${event.startTime}',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${context.l10n.translate('event.end')}:',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${event.endTime}',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 8),

                  // Descripción
                  Text(
                    context.l10n.translate('event.description'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    event.description ??
                        context.l10n.translate('event.noDescription'),
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
