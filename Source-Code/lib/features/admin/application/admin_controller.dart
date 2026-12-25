import 'package:material_ui/material_ui.dart';

import '../../items/domain/item_model.dart';
import '../domain/admin_models.dart';

/// Coordinates Admin Dashboard governance state for users, categories,
/// neighbourhood locations, flagged moderation, and community activity logs.
class AdminController extends ChangeNotifier {
  AdminController() {
    _users.addAll([
      const AdminUserAccount(
        id: 'u-1',
        name: 'Ragul N.',
        email: 'neighbour@findora.app',
        neighbourhood: 'Maple Grove',
        role: 'Admin',
        status: AdminUserStatus.verified,
        trustScore: 96,
      ),
      const AdminUserAccount(
        id: 'u-2',
        name: 'Ananya R.',
        email: 'ananya.r@findora.app',
        neighbourhood: 'Maple Grove',
        role: 'Resident',
        status: AdminUserStatus.verified,
        trustScore: 98,
      ),
      const AdminUserAccount(
        id: 'u-3',
        name: 'Karthik M.',
        email: 'karthik.m@findora.app',
        neighbourhood: 'Cedar Lane',
        role: 'Resident',
        status: AdminUserStatus.active,
        trustScore: 91,
      ),
      const AdminUserAccount(
        id: 'u-4',
        name: 'Priya S.',
        email: 'priya.s@findora.app',
        neighbourhood: 'Oakridge',
        role: 'Moderator',
        status: AdminUserStatus.verified,
        trustScore: 95,
      ),
    ]);

    for (final cat in ItemCategory.values) {
      if (cat == ItemCategory.all) continue;
      _categories.add(
        AdminCategoryConfig(
          id: 'cat-${cat.name}',
          name: cat.label,
          icon: cat.icon,
        ),
      );
    }

    _locations.addAll([
      const AdminLocationZone(
        id: 'loc-1',
        name: 'Maple Grove',
        radiusKm: 1.0,
      ),
      const AdminLocationZone(
        id: 'loc-2',
        name: 'Cedar Lane',
        radiusKm: 1.5,
      ),
      const AdminLocationZone(
        id: 'loc-3',
        name: 'Oakridge',
        radiusKm: 2.0,
      ),
      const AdminLocationZone(
        id: 'loc-4',
        name: 'Willow Creek',
        radiusKm: 1.0,
        active: false,
      ),
    ]);

    _activityLog.addAll([
      const AdminActivityEntry(
        id: 'act-1',
        title: 'Return verified in Maple Grove',
        subtitle: 'Wireless earbuds confirmed safely reunited by Dev K.',
        timestampLabel: '1h ago',
        icon: Icons.verified_outlined,
      ),
      const AdminActivityEntry(
        id: 'act-2',
        title: 'New neighbour verified',
        subtitle: 'Ananya R. earned Trusted Returner status.',
        timestampLabel: '3h ago',
        icon: Icons.verified_user_outlined,
      ),
      const AdminActivityEntry(
        id: 'act-3',
        title: 'Zone updated',
        subtitle: 'Maple Grove radius configured to 1.0 km.',
        timestampLabel: 'Yesterday',
        icon: Icons.map_outlined,
      ),
    ]);
  }

  final List<AdminUserAccount> _users = [];
  final List<AdminCategoryConfig> _categories = [];
  final List<AdminLocationZone> _locations = [];
  final List<AdminActivityEntry> _activityLog = [];

  List<AdminUserAccount> get users => List<AdminUserAccount>.unmodifiable(_users);
  List<AdminCategoryConfig> get categories =>
      List<AdminCategoryConfig>.unmodifiable(_categories);
  List<AdminLocationZone> get locations =>
      List<AdminLocationZone>.unmodifiable(_locations);
  List<AdminActivityEntry> get activityLog =>
      List<AdminActivityEntry>.unmodifiable(_activityLog);

  void setUserStatus(String userId, AdminUserStatus status) {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index == -1) return;
    final user = _users[index];
    _users[index] = user.copyWith(status: status);
    _recordActivity(
      title: 'User status updated: ${user.name}',
      subtitle: 'Account set to ${status.label}.',
      icon: status == AdminUserStatus.suspended
          ? Icons.block_outlined
          : Icons.verified_user_outlined,
    );
  }

  void toggleCategory(String categoryId) {
    final index = _categories.indexWhere((c) => c.id == categoryId);
    if (index == -1) return;
    final current = _categories[index];
    final next = current.copyWith(enabled: !current.enabled);
    _categories[index] = next;
    _recordActivity(
      title: 'Category ${next.enabled ? 'enabled' : 'disabled'}: ${next.name}',
      subtitle: 'Updated available reporting categories.',
      icon: Icons.category_outlined,
    );
  }

  void addCategory(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _categories.add(
      AdminCategoryConfig(
        id: 'cat-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        icon: Icons.label_outline,
      ),
    );
    _recordActivity(
      title: 'Category added: $trimmed',
      subtitle: 'Available for new lost and found reports.',
      icon: Icons.add_circle_outline,
    );
  }

  void toggleLocation(String locationId) {
    final index = _locations.indexWhere((l) => l.id == locationId);
    if (index == -1) return;
    final current = _locations[index];
    final next = current.copyWith(active: !current.active);
    _locations[index] = next;
    _recordActivity(
      title:
          'Neighbourhood ${next.active ? 'activated' : 'paused'}: ${next.name}',
      subtitle: 'Radius ${next.radiusKm.toStringAsFixed(1)} km.',
      icon: Icons.location_city_outlined,
    );
  }

  void addLocation(String name, {double radiusKm = 1.0}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _locations.add(
      AdminLocationZone(
        id: 'loc-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        radiusKm: radiusKm,
      ),
    );
    _recordActivity(
      title: 'Neighbourhood added: $trimmed',
      subtitle: 'Configured with ${radiusKm.toStringAsFixed(1)} km circle.',
      icon: Icons.add_location_alt_outlined,
    );
  }

  void logModerationAction(String title, String subtitle) {
    _recordActivity(
      title: title,
      subtitle: subtitle,
      icon: Icons.gavel_outlined,
    );
  }

  void _recordActivity({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    _activityLog.insert(
      0,
      AdminActivityEntry(
        id: 'act-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        subtitle: subtitle,
        timestampLabel: 'Just now',
        icon: icon,
      ),
    );
    notifyListeners();
  }
}
