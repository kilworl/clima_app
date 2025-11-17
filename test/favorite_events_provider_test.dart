// test/favorite_events_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clima_app/features/favorites/providers/favorites_providers.dart';
import 'package:clima_app/features/favorites/data/favorites_local_data_source.dart';

class InMemoryFavoritesDS extends FavoritesLocalDataSource {
  final List<String> _ids = [];
  @override
  Future<List<String>> getFavoriteIds() async => List.of(_ids);
  @override
  Future<void> addFavorite(String id) async {
    if (!_ids.contains(id)) _ids.add(id);
  }

  @override
  Future<void> removeFavorite(String id) async {
    _ids.remove(id);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('toggleFavorite adds and removes', () async {
    final container = ProviderContainer(
      overrides: [
        favoritesLocalDataSourceProvider.overrideWithValue(
          InMemoryFavoritesDS(),
        ),
      ],
    );
    final notifier = container.read(favoriteEventsProvider.notifier);
    await notifier.toggleFavorite('e1');
    expect(container.read(favoriteEventsProvider).contains('e1'), true);
    await notifier.toggleFavorite('e1');
    expect(container.read(favoriteEventsProvider).contains('e1'), false);
  });
}
