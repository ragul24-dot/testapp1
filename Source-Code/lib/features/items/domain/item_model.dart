import 'package:material_ui/material_ui.dart';

import '../../location/application/location_service.dart';
import '../../location/domain/neighbourhood_location.dart';
import '../../report/domain/report_photo.dart';

/// Whether a neighbourhood post is reporting a missing or discovered item.
enum ReportType { lost, found }

/// Resolution lifecycle for a neighbourhood item report.
enum ReportStatus { open, reunited }

/// Preferred method for neighbours to reach the reporter.
enum ContactPreference {
  inAppChat('In-app message', Icons.chat_bubble_outline),
  phoneCall('Phone call', Icons.call_outlined),
  smsText('SMS / Text', Icons.sms_outlined),
  email('Email', Icons.mail_outline);

  const ContactPreference(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Standard neighbourhood item categories.
enum ItemCategory {
  all('All', Icons.grid_view_rounded),
  keys('Keys', Icons.vpn_key_outlined),
  pets('Pets', Icons.pets_outlined),
  wallets('Wallets', Icons.account_balance_wallet_outlined),
  electronics('Electronics', Icons.devices_outlined),
  documents('Documents', Icons.badge_outlined),
  other('Other', Icons.inventory_2_outlined);

  const ItemCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Core neighbourhood lost-and-found item entity.
@immutable
class ItemReport {
  const ItemReport({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    required this.category,
    required this.neighbourhood,
    required this.landmark,
    required this.distanceLabel,
    required this.timeAgo,
    required this.reporterName,
    this.photoLabel,
    this.photos = const [],
    this.eventDateLabel,
    this.eventTimeLabel,
    this.contactPreference = ContactPreference.inAppChat,
    this.contactDetail,
    this.storageDetails,
    this.additionalNotes,
    this.location,
  });

  final String id;
  final String title;
  final String description;
  final ReportType type;
  final ReportStatus status;
  final ItemCategory category;
  final String neighbourhood;
  final String landmark;
  final String distanceLabel;
  final String timeAgo;
  final String reporterName;
  final String? photoLabel;
  final List<ReportPhoto> photos;
  final String? eventDateLabel;
  final String? eventTimeLabel;
  final ContactPreference contactPreference;
  final String? contactDetail;
  final String? storageDetails;
  final String? additionalNotes;
  final NeighbourhoodLocation? location;

  String? get primaryPhotoLabel =>
      photos.isNotEmpty ? photos.first.fileName : photoLabel;

  String get publicLocationLabel => location != null
      ? '${location!.neighbourhood} · ${location!.publicSummaryLabel}'
      : '$neighbourhood · $landmark';

  String get effectiveDistanceLabel => LocationService.formatDistanceFromUser(
        location,
        fallback: distanceLabel,
      );

  double get distanceMetersFromUser {
    if (location == null) return double.maxFinite;
    return LocationService.distanceMetersBetween(
      LocationService.currentUserLocation.latitude,
      LocationService.currentUserLocation.longitude,
      location!.displayLatitude,
      location!.displayLongitude,
    );
  }
}
