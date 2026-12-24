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
}
