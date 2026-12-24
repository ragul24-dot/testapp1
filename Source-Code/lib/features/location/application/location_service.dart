import 'dart:math' as math;

import '../domain/neighbourhood_location.dart';

/// Offline-first neighbourhood geocoding, address search, and current location helper.
abstract final class LocationService {
  // Bounding box for the interactive neighbourhood map canvas.
  static const double minLat = 11.0120;
  static const double maxLat = 11.0240;
  static const double minLng = 76.9500;
  static const double maxLng = 76.9640;

  static const NeighbourhoodLocation currentUserLocation = NeighbourhoodLocation(
    latitude: 11.0184,
    longitude: 76.9562,
    neighbourhood: 'Maple Grove',
    addressLabel: 'Maple Park North Gate',
    privacyMode: LocationPrivacyMode.approximateZone,
  );

  static const List<NeighbourhoodLocation> knownPlaces = [
    NeighbourhoodLocation(
      latitude: 11.0184,
      longitude: 76.9562,
      neighbourhood: 'Maple Grove',
      addressLabel: 'Maple Park North Gate',
    ),
    NeighbourhoodLocation(
      latitude: 11.0206,
      longitude: 76.9534,
      neighbourhood: 'Cedar Lane',
      addressLabel: 'Corner Bakery & Cedar Lane',
    ),
    NeighbourhoodLocation(
      latitude: 11.0148,
      longitude: 76.9598,
      neighbourhood: 'Oakridge',
      addressLabel: 'Oakridge Bus Stop #4',
    ),
    NeighbourhoodLocation(
      latitude: 11.0218,
      longitude: 76.9588,
      neighbourhood: 'Maple Grove',
      addressLabel: 'Neighbourhood Library Plaza',
    ),
    NeighbourhoodLocation(
      latitude: 11.0162,
      longitude: 76.9524,
      neighbourhood: 'Maple Grove',
      addressLabel: 'Community Tennis Court',
    ),
    NeighbourhoodLocation(
      latitude: 11.0195,
      longitude: 76.9612,
      neighbourhood: 'Willow Creek',
      addressLabel: 'Willow Creek Market Square',
    ),
  ];

  static Future<NeighbourhoodLocation> fetchCurrentLocation({
    LocationPrivacyMode privacyMode = LocationPrivacyMode.approximateZone,
  }) async {
    return currentUserLocation.copyWith(privacyMode: privacyMode);
  }

  static List<NeighbourhoodLocation> searchAddresses(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return knownPlaces;

    return knownPlaces.where((place) {
      return place.addressLabel.toLowerCase().contains(normalized) ||
          place.neighbourhood.toLowerCase().contains(normalized);
    }).toList();
  }

  /// Resolves dragged map coordinates to the nearest neighbourhood landmark.
  static NeighbourhoodLocation reverseGeocode(
    double latitude,
    double longitude, {
    LocationPrivacyMode privacyMode = LocationPrivacyMode.approximateZone,
  }) {
    final clampedLat = latitude.clamp(minLat, maxLat);
    final clampedLng = longitude.clamp(minLng, maxLng);

    var nearest = knownPlaces.first;
    var bestDistance = double.infinity;

    for (final place in knownPlaces) {
      final dLat = place.latitude - clampedLat;
      final dLng = place.longitude - clampedLng;
      final dist = math.sqrt(dLat * dLat + dLng * dLng);
      if (dist < bestDistance) {
        bestDistance = dist;
        nearest = place;
      }
    }

    return NeighbourhoodLocation(
      latitude: clampedLat,
      longitude: clampedLng,
      neighbourhood: nearest.neighbourhood,
      addressLabel: bestDistance < 0.0022
          ? nearest.addressLabel
          : 'Near ${nearest.addressLabel}',
      privacyMode: privacyMode,
    );
  }

  /// Computes great-circle distance in meters using the Haversine formula.
  static double distanceMetersBetween(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earthRadiusMeters = 6371000.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  static String formatDistanceFromUser(
    NeighbourhoodLocation? location, {
    required String fallback,
  }) {
    if (location == null) return fallback;
    final meters = distanceMetersBetween(
      currentUserLocation.latitude,
      currentUserLocation.longitude,
      location.displayLatitude,
      location.displayLongitude,
    );
    if (meters < 100) return '< 100 m away';
    if (meters < 1000) {
      final rounded = ((meters / 50).round() * 50).clamp(100, 950);
      return '$rounded m away';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km away';
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);
}
