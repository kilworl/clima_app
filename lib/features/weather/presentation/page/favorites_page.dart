import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/providers.dart';
import '../../../weather/data/models/weather_event.dart';
import '../../../weather/presentation/widgets/event_item.dart';
import '../../../favorites/providers/favorites_providers.dart';
import '../../../../core/l10n/app_localizations.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesIds = ref.watch(favoriteEventsProvider);
    final eventsAsync = ref.watch(weatherEventsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.favorites)),
      body: eventsAsync.when(
        data: (events) {
          final favoriteEvents = events
              .where((e) => favoritesIds.contains(e.id))
              .toList(growable: false);

          if (favoriteEvents.isEmpty) {
            return Center(child: Text(context.noFavorites));
          }

          return ListView.builder(
            itemCount: favoriteEvents.length,
            itemBuilder: (context, index) {
              final WeatherEvent event = favoriteEvents[index];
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(context.unknownError)),
      ),
    );
  }
}
