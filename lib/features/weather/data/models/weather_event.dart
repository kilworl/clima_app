class WeatherEvent {
  final String name;
  final String type;
  final DateTime startTime;
  final DateTime endTime;
  final String? severity;
  final String? description;

  WeatherEvent({
    required this.name,
    required this.type,
    required this.startTime,
    required this.endTime,
    this.severity,
    this.description,
  });

  factory WeatherEvent.fromJson(Map<String, dynamic> json) {
    return WeatherEvent(
      name: (json['name'] ?? '') as String,
      type: (json['type'] ?? '') as String,
      startTime: DateTime.parse(json['start'] as String),
      endTime: DateTime.parse(json['end'] as String),
      severity: json['severity'] as String?,
      description: json['description'] as String?,
    );
  }
}

/// Id simple para usar en favoritos
extension WeatherEventId on WeatherEvent {
  String get id => '$name|${startTime.toIso8601String()}';
}
