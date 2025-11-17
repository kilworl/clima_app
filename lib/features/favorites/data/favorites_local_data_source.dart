import 'package:shared_preferences/shared_preferences.dart';

class FavoritesLocalDataSource {
  static const _key = 'favorite_events_ids';

  Future<List<String>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? <String>[];
  }

  Future<void> _saveFavoriteIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids);
  }

  Future<void> addFavorite(String id) async {
    final current = await getFavoriteIds();
    if (!current.contains(id)) {
      current.add(id);
      await _saveFavoriteIds(current);
    }
  }

  Future<void> removeFavorite(String id) async {
    final current = await getFavoriteIds();
    if (current.remove(id)) {
      await _saveFavoriteIds(current);
    }
  }
}
