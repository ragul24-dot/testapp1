import 'package:material_ui/material_ui.dart';

/// Account status managed inside the Findora Admin Dashboard.
enum AdminUserStatus {
  verified('Verified'),
  active('Active'),
  suspended('Suspended');

  const AdminUserStatus(this.label);

  final String label;
}

/// Community member record visible to administrators.
@immutable
class AdminUserAccount {
  const AdminUserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.neighbourhood,
    required this.role,
    required this.status,
    required this.trustScore,
  });

  final String id;
  final String name;
  final String email;
  final String neighbourhood;
  final String role;
  final AdminUserStatus status;
  final int trustScore;

  AdminUserAccount copyWith({
    AdminUserStatus? status,
    String? role,
    int? trustScore,
  }) {
    return AdminUserAccount(
      id: id,
      name: name,
      email: email,
      neighbourhood: neighbourhood,
      role: role ?? this.role,
      status: status ?? this.status,
      trustScore: trustScore ?? this.trustScore,
    );
  }
}

/// Configurable item category managed by admins.
@immutable
class AdminCategoryConfig {
  const AdminCategoryConfig({
    required this.id,
    required this.name,
    required this.icon,
    this.enabled = true,
  });

  final String id;
  final String name;
  final IconData icon;
  final bool enabled;

  AdminCategoryConfig copyWith({bool? enabled, String? name}) {
    return AdminCategoryConfig(
      id: id,
      name: name ?? this.name,
      icon: icon,
      enabled: enabled ?? this.enabled,
    );
  }
}

/// Configurable neighbourhood zone managed by admins.
@immutable
class AdminLocationZone {
  const AdminLocationZone({
    required this.id,
    required this.name,
    required this.radiusKm,
    this.active = true,
  });

  final String id;
  final String name;
  final double radiusKm;
  final bool active;

  AdminLocationZone copyWith({bool? active, double? radiusKm}) {
    return AdminLocationZone(
      id: id,
      name: name,
      radiusKm: radiusKm ?? this.radiusKm,
      active: active ?? this.active,
    );
  }
}

/// Entry in the Admin Dashboard community activity audit feed.
@immutable
class AdminActivityEntry {
  const AdminActivityEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestampLabel,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timestampLabel;
  final IconData icon;
}
