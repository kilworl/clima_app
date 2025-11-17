import 'package:equatable/equatable.dart';

class Location extends Equatable {
  final double latitude;
  final double longitude;
  final String? name;
  final String? country;
  final String? state;
  final bool isCurrentLocation;

  const Location({
    required this.latitude,
    required this.longitude,
    this.name,
    this.country,
    this.state,
    this.isCurrentLocation = false,
  });

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    name,
    country,
    state,
    isCurrentLocation,
  ];

  Location copyWith({
    double? latitude,
    double? longitude,
    String? name,
    String? country,
    String? state,
    bool? isCurrentLocation,
  }) {
    return Location(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      name: name ?? this.name,
      country: country ?? this.country,
      state: state ?? this.state,
      isCurrentLocation: isCurrentLocation ?? this.isCurrentLocation,
    );
  }

  String get displayName {
    final parts = [name, state, country].where((part) => part != null).toList();
    return parts.join(', ');
  }
}
