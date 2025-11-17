import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/weather_event.dart';
import '../../../favorites/providers/favorites_providers.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../common/providers.dart';

class EventItem extends ConsumerWidget {
  final WeatherEvent event;
  final VoidCallback? onTap;

  const EventItem({super.key, required this.event, this.onTap});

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
    final favorites = ref.watch(favoriteEventsProvider);
    final isFav = favorites.contains(event.id);

    final severityColor = _severityColor(event.severity);
    final icon = _eventIcon(event.type);

    final mode = ref.watch(themeModeProvider);
    final isDay = mode == 'day';
    final isNight = mode == 'night';
    final cardColor = isDay
        ? Colors.white
        : (isNight ? Colors.black : const Color(0xFF1E3C72));
    final primary = isDay ? Colors.black : Colors.white;
    final secondary = isDay ? Colors.black54 : Colors.white70;

    return Container(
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
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                // Icono + banda de severidad
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        severityColor.withOpacity(0.15),
                        severityColor.withOpacity(0.35),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(icon, color: severityColor, size: 22),
                ),
                const SizedBox(width: 12),

                // Texto principal
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hero(
                        tag: event.id,
                        child: Text(
                          event.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${event.type} · '
                        '${event.severity ?? context.l10n.translate('event.noSeverity')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: secondary),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  key: const Key('fav_button'),
                  tooltip: 'favorite_button',
                  icon: Icon(
                    isFav ? Icons.star : Icons.star_border,
                    color: isFav ? Colors.amber : secondary,
                    size: 22,
                  ),
                  onPressed: () {
                    ref
                        .read(favoriteEventsProvider.notifier)
                        .toggleFavorite(event.id);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
