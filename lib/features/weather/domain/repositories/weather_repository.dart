import 'package:clima_app/features/weather/data/models/weather_day.dart';
import 'package:clima_app/features/weather/data/models/weather_event.dart';

abstract class WeatherRepository {
  Future<List<WeatherDay>> getLast5Days(String location);
  Future<List<WeatherEvent>> getEvents(String location);
}
