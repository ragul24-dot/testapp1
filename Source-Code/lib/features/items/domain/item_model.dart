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

/// Single step in a report's resolution timeline.
@immutable
class ReportTimelineEvent {
  const ReportTimelineEvent({
    required this.title,
    required this.subtitle,
    required this.timestampLabel,
    required this.icon,
    required this.isCompleted,
  });

  final String title;
  final String subtitle;
  final String timestampLabel;
  final IconData icon;
  final bool isCompleted;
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

  List<ReportTimelineEvent> get timelineEvents {
    final whenSummary = [
      ?eventDateLabel,
      ?eventTimeLabel,
    ].join(' · ');

    return [
      ReportTimelineEvent(
        title: type == ReportType.lost
            ? 'Reported lost'
            : 'Reported found',
        subtitle: whenSummary.isNotEmpty
            ? '$whenSummary · $publicLocationLabel'
            : publicLocationLabel,
        timestampLabel: timeAgo,
        icon: type == ReportType.lost
            ? Icons.search_outlined
            : Icons.volunteer_activism_outlined,
        isCompleted: true,
      ),
      ReportTimelineEvent(
        title: 'Shared with $neighbourhood neighbours',
        subtitle: 'Visible within the 1 km trusted community circle',
        timestampLabel: timeAgo,
        icon: Icons.groups_outlined,
        isCompleted: true,
      ),
      if (status == ReportStatus.reunited)
        const ReportTimelineEvent(
          title: 'Marked as resolved · Reunited',
          subtitle: 'Confirmed safe return with the community',
          timestampLabel: 'Resolved',
          icon: Icons.verified_outlined,
          isCompleted: true,
        )
      else
        const ReportTimelineEvent(
          title: 'Awaiting match or handover',
          subtitle: 'Neighbours nearby can contact the reporter',
          timestampLabel: 'Open',
          icon: Icons.schedule_outlined,
          isCompleted: false,
        ),
    ];
  }

  ItemReport copyWith({
    ReportStatus? status,
    String? timeAgo,
  }) {
    return ItemReport(
      id: id,
      title: title,
      description: description,
      type: type,
      status: status ?? this.status,
      category: category,
      neighbourhood: neighbourhood,
      landmark: landmark,
      distanceLabel: distanceLabel,
      timeAgo: timeAgo ?? this.timeAgo,
      reporterName: reporterName,
      photoLabel: photoLabel,
      photos: photos,
      eventDateLabel: eventDateLabel,
      eventTimeLabel: eventTimeLabel,
      contactPreference: contactPreference,
      contactDetail: contactDetail,
      storageDetails: storageDetails,
      additionalNotes: additionalNotes,
      location: location,
    );
  }
}
