import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

import 'models/weather_day.dart';
import 'models/weather_event.dart';
import 'weather_api_client.dart';

import '../domain/repositories/weather_repository.dart' as domain;

class WeatherRepositoryImpl implements domain.WeatherRepository {
  final WeatherApiClient apiClient;
  final Logger logger;

  static const _cacheLast5Prefix = 'cache_last5_';
  static const _cacheEventsPrefix = 'cache_events_';
  static const _ttlMs = 30 * 60 * 1000;

  WeatherRepositoryImpl(this.apiClient, this.logger);

  bool _isFresh(Map<String, dynamic> json) {
    final ts = (json['__ts'] as int?) ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    return now - ts < _ttlMs;
  }

  String _sanitizeLocation(String location) {
    // Para usar como key en shared_preferences
    return location.replaceAll(' ', '_');
  }

  Future<void> _saveCache(String key, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final wrapped = Map<String, dynamic>.from(data);
    wrapped['__ts'] = DateTime.now().millisecondsSinceEpoch;
    await prefs.setString(key, json.encode(wrapped));
  }

  Future<Map<String, dynamic>?> _loadCache(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(key);
    if (text == null) return null;
    try {
      return json.decode(text) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<WeatherDay>> getLast5Days(String location) async {
    final sanitized = _sanitizeLocation(location);
    final lang = apiClient.languageCode;
    final cacheKey = '$_cacheLast5Prefix${sanitized}_$lang';

    final cached = await _loadCache(cacheKey);
    if (cached != null && _isFresh(cached)) {
      final days = (cached['days'] as List<dynamic>? ?? []);
      final last5 = days.take(5).toList();
      return last5
          .map((e) => WeatherDay.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    try {
      logger.i('repo.getLast5Days(' + location + ', lang=' + lang + ')');
      final jsonResponse = await apiClient.getLast30DaysTimeline(location);
      await _saveCache(cacheKey, jsonResponse);
      final days = (jsonResponse['days'] as List<dynamic>? ?? []);
      final last5 = days.take(5).toList();
      return last5
          .map((e) => WeatherDay.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      if (cached != null) {
        final days = (cached['days'] as List<dynamic>? ?? []);
        final last5 = days.take(5).toList();
        return last5
            .map((e) => WeatherDay.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }

  @override
  Future<List<WeatherEvent>> getEvents(String location) async {
    final sanitized = _sanitizeLocation(location);
    final lang = apiClient.languageCode;
    final cacheKey = '$_cacheEventsPrefix${sanitized}_$lang';

    final cached = await _loadCache(cacheKey);
    if (cached != null && _isFresh(cached)) {
      final events = (cached['events'] as List<dynamic>? ?? []);
      return events
          .map((e) => WeatherEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    try {
      logger.i('repo.getEvents(' + location + ', lang=' + lang + ')');
      final jsonResponse = await apiClient.getEvents(location, days: 30);
      var events = (jsonResponse['events'] as List<dynamic>? ?? []);
      if (events.isEmpty) {
        final jsonLong = await apiClient.getEvents(location, days: 365);
        events = (jsonLong['events'] as List<dynamic>? ?? []);
        await _saveCache(cacheKey, jsonLong);
      } else {
        await _saveCache(cacheKey, jsonResponse);
      }
      return events
          .map((e) => WeatherEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      if (cached != null) {
        final events = (cached['events'] as List<dynamic>? ?? []);
        return events
            .map((e) => WeatherEvent.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }
}
