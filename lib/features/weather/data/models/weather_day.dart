class WeatherDay {
  final DateTime date;
  final double temp;
  final double tempMax;
  final double tempMin;
  final String description;
  final double? feelsLike;
  final int? humidity;
  final double? windSpeed;
  final int? uvIndex;
  final double? visibility;
  final int? precipProb;
  final DateTime? sunrise;
  final DateTime? sunset;
  final String? icon;

  WeatherDay({
    required this.date,
    required this.temp,
    required this.tempMax,
    required this.tempMin,
    required this.description,
    this.feelsLike,
    this.humidity,
    this.windSpeed,
    this.uvIndex,
    this.visibility,
    this.precipProb,
    this.sunrise,
    this.sunset,
    this.icon,
  });

  factory WeatherDay.fromJson(Map<String, dynamic> json) {
    DateTime? _tryParse(String? s) {
      if (s == null || s.isEmpty) return null;
      try { return DateTime.parse(s); } catch (_) { return null; }
    }
    double? _numToDouble(dynamic v) => v == null ? null : (v as num).toDouble();
    int? _numToInt(dynamic v) => v == null ? null : (v as num).toInt();

    return WeatherDay(
      date: DateTime.parse(json['datetime'] as String),
      temp: (json['temp'] as num).toDouble(),
      tempMax: (json['tempmax'] as num).toDouble(),
      tempMin: (json['tempmin'] as num).toDouble(),
      description: (json['description'] ?? '') as String,
      feelsLike: _numToDouble(json['feelslike']),
      humidity: _numToInt(json['humidity']),
      windSpeed: _numToDouble(json['windspeed']),
      uvIndex: _numToInt(json['uvindex']),
      visibility: _numToDouble(json['visibility']),
      precipProb: _numToInt(json['precipprob']),
      sunrise: _tryParse(json['sunrise'] as String?),
      sunset: _tryParse(json['sunset'] as String?),
      icon: json['icon'] as String?,
    );
  }
}
