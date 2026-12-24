import 'package:material_ui/material_ui.dart';

/// Controls how precisely an item's coordinates and label are shown publicly.
enum LocationPrivacyMode {
  approximateZone('Approximate zone (~250 m)', Icons.shield_outlined),
  exactLandmark('Exact landmark pin', Icons.location_on_outlined);

  const LocationPrivacyMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Neighbourhood geographic selection with privacy-friendly display helpers.
@immutable
class NeighbourhoodLocation {
  const NeighbourhoodLocation({
    required this.latitude,
    required this.longitude,
    required this.neighbourhood,
    required this.addressLabel,
    this.privacyMode = LocationPrivacyMode.approximateZone,
  });

  final double latitude;
  final double longitude;
  final String neighbourhood;
  final String addressLabel;
  final LocationPrivacyMode privacyMode;

  bool get isApproximate => privacyMode == LocationPrivacyMode.approximateZone;

  /// Rounds coordinates to ~220-250m grid when privacy mode is enabled.
  double get displayLatitude =>
      isApproximate ? _snapToGrid(latitude) : latitude;

  double get displayLongitude =>
      isApproximate ? _snapToGrid(longitude) : longitude;

  String get publicSummaryLabel => isApproximate
      ? 'Near $addressLabel (~250 m zone)'
      : addressLabel;

  String get formattedCoordinates {
    final lat = displayLatitude.toStringAsFixed(isApproximate ? 3 : 4);
    final lng = displayLongitude.toStringAsFixed(isApproximate ? 3 : 4);
    return isApproximate ? '$lat, $lng (±250 m)' : '$lat, $lng';
  }

  NeighbourhoodLocation copyWith({
    double? latitude,
    double? longitude,
    String? neighbourhood,
    String? addressLabel,
    LocationPrivacyMode? privacyMode,
  }) {
    return NeighbourhoodLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      addressLabel: addressLabel ?? this.addressLabel,
      privacyMode: privacyMode ?? this.privacyMode,
    );
  }

  static double _snapToGrid(double value) {
    const step = 0.002;
    return (value / step).round() * step;
  }
}
