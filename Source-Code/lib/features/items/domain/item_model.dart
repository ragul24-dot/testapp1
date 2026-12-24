import 'package:material_ui/material_ui.dart';

/// Whether a neighbourhood post is reporting a missing or discovered item.
enum ReportType { lost, found }

/// Resolution lifecycle for a neighbourhood item report.
enum ReportStatus { open, reunited }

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
}
