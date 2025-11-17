import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/favorites_local_data_source.dart';

final favoritesLocalDataSourceProvider = Provider<FavoritesLocalDataSource>((
  ref,
) {
  return FavoritesLocalDataSource();
});

class FavoriteEventsNotifier extends Notifier<Set<String>> {
  late final FavoritesLocalDataSource _localDataSource;

  @override
  Set<String> build() {
    _localDataSource = ref.read(favoritesLocalDataSourceProvider);
    _loadFromStorage();
    return <String>{};
  }

  Future<void> _loadFromStorage() async {
    final ids = await _localDataSource.getFavoriteIds();
    if (!ref.mounted) return;
    state = ids.toSet();
  }

  Future<void> toggleFavorite(String id) async {
    final newState = {...state};

    if (newState.contains(id)) {
      await _localDataSource.removeFavorite(id);
      newState.remove(id);
    } else {
      await _localDataSource.addFavorite(id);
      newState.add(id);
    }

    state = newState;
  }

  bool isFavorite(String id) => state.contains(id);
}

final favoriteEventsProvider =
    NotifierProvider<FavoriteEventsNotifier, Set<String>>(
      FavoriteEventsNotifier.new,
    );
