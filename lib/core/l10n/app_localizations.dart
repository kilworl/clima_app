import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;
  Map<String, dynamic> _localizedStrings = {};

  AppLocalizations(this.locale);

  // Helper method to keep the code in the widgets concise
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // Static member to have a simple access to the delegate from the MaterialApp
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    // Load the language JSON file from the "assets/translations" folder
    String jsonString = await rootBundle.loadString(
      'assets/translations/${locale.languageCode}.json',
    );
    Map<String, dynamic> jsonMap = json.decode(jsonString);
    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value);
    });
    return true;
  }

  // This method will be called from every widget which needs a localized text
  String translate(String key) {
    // Split the key by dots to handle nested JSON objects
    List<String> keys = key.split('.');
    dynamic value = _localizedStrings;

    for (var k in keys) {
      if (value is Map && value.containsKey(k)) {
        value = value[k];
      } else {
        return '[$key]'; // Return the key if not found (for debugging)
      }
    }

    return value?.toString() ?? '[$key]';
  }

  // Helper methods for common translations
  String get appTitle => translate('appTitle');
  String get searchHint => translate('searchHint');
  String get currentLocation => translate('currentLocation');
  String get feelsLike => translate('feelsLike');
  String get humidity => translate('humidity');
  String get wind => translate('wind');
  String get pressure => translate('pressure');
  String get uvIndex => translate('uvIndex');
  String get visibility => translate('visibility');
  String get sunrise => translate('sunrise');
  String get sunset => translate('sunset');
  String get today => translate('today');
  String get hourlyForecast => translate('hourlyForecast');
  String get dailyForecast => translate('dailyForecast');
  String get weatherDetails => translate('weatherDetails');
  String get addToFavorites => translate('addToFavorites');
  String get removeFromFavorites => translate('removeFromFavorites');
  String get favorites => translate('favorites');
  String get noFavorites => translate('noFavorites');
  String get settings => translate('settings');
  String get language => translate('language');
  String get units => translate('units');
  String get metric => translate('metric');
  String get imperial => translate('imperial');
  String get theme => translate('theme');
  String get lightTheme => translate('lightTheme');
  String get darkTheme => translate('darkTheme');
  String get systemTheme => translate('systemTheme');
  String get about => translate('about');
  String get version => translate('version');

  // Dynamic translations with parameters
  String forecast(int days) =>
      translate('forecast').replaceAll('{days}', days.toString());

  // Error messages
  String get locationNotFound => translate('error.locationNotFound');
  String get networkError => translate('error.networkError');
  String get unknownError => translate('error.unknownError');
  String get locationPermissionDenied =>
      translate('error.locationPermissionDenied');
  String get locationServiceDisabled =>
      translate('error.locationServiceDisabled');

  // Weather conditions
  String getWeatherCondition(String condition) {
    try {
      return translate('weatherConditions.$condition');
    } catch (_) {
      return condition;
    }
  }

  // Date and time
  String getDayOfWeek(int day) {
    final days = List<String>.from(translate('daysOfWeek').split(','));
    return days[day % 7];
  }

  String getShortDayOfWeek(int day) {
    final days = List<String>.from(translate('shortDays').split(','));
    return days[day % 7];
  }

  String getMonth(int month) {
    final months = List<String>.from(translate('months').split(','));
    return months[month % 12];
  }
}

// LocalizationsDelegate is a factory for a set of localized resources
class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  // This delegate instance will never change (it doesn't even have fields!)
  // It can provide a constant constructor.
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    // Include all of your supported language codes here
    return ['en', 'es'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    // AppLocalizations class is where the JSON loading actually runs
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

// Extension to easily access translations in the code
extension LocalizationExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  // Shortcut for common translations
  String get appTitle => l10n.appTitle;
  String get searchHint => l10n.searchHint;
  String get currentLocation => l10n.currentLocation;
  String get feelsLike => l10n.feelsLike;
  String get humidity => l10n.humidity;
  String get wind => l10n.wind;
  String get pressure => l10n.pressure;
  String get uvIndex => l10n.uvIndex;
  String get visibility => l10n.visibility;
  String get sunrise => l10n.sunrise;
  String get sunset => l10n.sunset;
  String get today => l10n.today;
  String get hourlyForecast => l10n.hourlyForecast;
  String get dailyForecast => l10n.dailyForecast;
  String get weatherDetails => l10n.weatherDetails;
  String get addToFavorites => l10n.addToFavorites;
  String get removeFromFavorites => l10n.removeFromFavorites;
  String get favorites => l10n.favorites;
  String get noFavorites => l10n.noFavorites;
  String get settings => l10n.settings;
  String get language => l10n.language;
  String get units => l10n.units;
  String get metric => l10n.metric;
  String get imperial => l10n.imperial;
  String get theme => l10n.theme;
  String get lightTheme => l10n.lightTheme;
  String get darkTheme => l10n.darkTheme;
  String get systemTheme => l10n.systemTheme;
  String get about => l10n.about;
  String get version => l10n.version;

  // Error messages
  String get locationNotFound => l10n.locationNotFound;
  String get networkError => l10n.networkError;
  String get unknownError => l10n.unknownError;
  String get locationPermissionDenied => l10n.locationPermissionDenied;
  String get locationServiceDisabled => l10n.locationServiceDisabled;

  // Dynamic translations
  String forecast(int days) => l10n.forecast(days);
  String getWeatherCondition(String condition) =>
      l10n.getWeatherCondition(condition);
  String getDayOfWeek(int day) => l10n.getDayOfWeek(day);
  String getShortDayOfWeek(int day) => l10n.getShortDayOfWeek(day);
  String getMonth(int month) => l10n.getMonth(month);
}
