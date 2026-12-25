import 'package:material_ui/material_ui.dart';

import '../../location/application/location_service.dart';
import '../../location/domain/neighbourhood_location.dart';
import '../../report/domain/report_photo.dart';

/// Whether a neighbourhood post is reporting a missing or discovered item.
enum ReportType { lost, found }

/// Public card badge status for feed filtering and resolution display.
enum ReportStatus { open, reunited }

/// Granular lifecycle statuses managed by the report owner.
enum ReportLifecycle {
  active('Active', Icons.radio_button_checked),
  matched('Matched', Icons.auto_awesome_outlined),
  returned('Returned', Icons.verified_outlined),
  closed('Closed', Icons.lock_outline);

  const ReportLifecycle(this.label, this.icon);

  final String label;
  final IconData icon;

  ReportStatus get publicStatus => switch (this) {
        ReportLifecycle.active || ReportLifecycle.matched => ReportStatus.open,
        ReportLifecycle.returned ||
        ReportLifecycle.closed =>
          ReportStatus.reunited,
      };
}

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
    this.lifecycle = ReportLifecycle.active,
    this.isArchived = false,
    this.isOwnReport = false,
    this.isReturnConfirmed = false,
    this.returnConfirmationCount = 0,
    this.isFlaggedSuspicious = false,
    this.suspiciousReason,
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
  final ReportLifecycle lifecycle;
  final bool isArchived;
  final bool isOwnReport;
  final bool isReturnConfirmed;
  final int returnConfirmationCount;
  final bool isFlaggedSuspicious;
  final String? suspiciousReason;
  final String? photoLabel;
  final List<ReportPhoto> photos;
  final String? eventDateLabel;
  final String? eventTimeLabel;
  final ContactPreference contactPreference;
  final String? contactDetail;
  final String? storageDetails;
  final String? additionalNotes;
  final NeighbourhoodLocation? location;

  ReportLifecycle get effectiveLifecycle {
    if (status == ReportStatus.reunited &&
        (lifecycle == ReportLifecycle.active ||
            lifecycle == ReportLifecycle.matched)) {
      return ReportLifecycle.returned;
    }
    return lifecycle;
  }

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
    final resolvedLifecycle = effectiveLifecycle;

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
      if (resolvedLifecycle == ReportLifecycle.matched)
        const ReportTimelineEvent(
          title: 'Potential match identified',
          subtitle: 'Owner and finder are verifying item details',
          timestampLabel: 'Matched',
          icon: Icons.auto_awesome_outlined,
          isCompleted: true,
        ),
      if (status == ReportStatus.reunited ||
          resolvedLifecycle == ReportLifecycle.returned ||
          resolvedLifecycle == ReportLifecycle.closed)
        ReportTimelineEvent(
          title: resolvedLifecycle == ReportLifecycle.closed
              ? 'Report closed'
              : 'Marked as resolved · Reunited',
          subtitle: isReturnConfirmed
              ? 'Community-verified return ($returnConfirmationCount confirmation${returnConfirmationCount == 1 ? '' : 's'})'
              : 'Confirmed safe return with the community',
          timestampLabel: resolvedLifecycle == ReportLifecycle.closed
              ? 'Closed'
              : 'Resolved',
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
    String? title,
    String? description,
    ReportType? type,
    ReportStatus? status,
    ItemCategory? category,
    String? neighbourhood,
    String? landmark,
    String? timeAgo,
    ReportLifecycle? lifecycle,
    bool? isArchived,
    bool? isOwnReport,
    bool? isReturnConfirmed,
    int? returnConfirmationCount,
    bool? isFlaggedSuspicious,
    String? suspiciousReason,
    String? photoLabel,
    List<ReportPhoto>? photos,
    String? eventDateLabel,
    String? eventTimeLabel,
    ContactPreference? contactPreference,
    String? contactDetail,
    String? storageDetails,
    String? additionalNotes,
    NeighbourhoodLocation? location,
  }) {
    return ItemReport(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      category: category ?? this.category,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      landmark: landmark ?? this.landmark,
      distanceLabel: distanceLabel,
      timeAgo: timeAgo ?? this.timeAgo,
      reporterName: reporterName,
      lifecycle: lifecycle ?? this.lifecycle,
      isArchived: isArchived ?? this.isArchived,
      isOwnReport: isOwnReport ?? this.isOwnReport,
      isReturnConfirmed: isReturnConfirmed ?? this.isReturnConfirmed,
      returnConfirmationCount:
          returnConfirmationCount ?? this.returnConfirmationCount,
      isFlaggedSuspicious: isFlaggedSuspicious ?? this.isFlaggedSuspicious,
      suspiciousReason: suspiciousReason ?? this.suspiciousReason,
      photoLabel: photoLabel ?? this.photoLabel,
      photos: photos ?? this.photos,
      eventDateLabel: eventDateLabel ?? this.eventDateLabel,
      eventTimeLabel: eventTimeLabel ?? this.eventTimeLabel,
      contactPreference: contactPreference ?? this.contactPreference,
      contactDetail: contactDetail ?? this.contactDetail,
      storageDetails: storageDetails ?? this.storageDetails,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      location: location ?? this.location,
    );
  }
}
