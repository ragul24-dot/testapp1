import 'package:material_ui/material_ui.dart';

import '../../items/domain/item_model.dart';
import '../../matching/application/item_matcher.dart';
import '../domain/app_notification.dart';

/// Coordinates Findora notifications across messages, matches, report updates,
/// saved searches, and neighbourhood community announcements.
class NotificationsController extends ChangeNotifier {
  NotificationsController() {
    _savedSearches.addAll([
      const SavedSearchAlert(
        id: 'saved-1',
        label: 'Keys · Maple Grove',
        category: ItemCategory.keys,
        neighbourhood: 'Maple Grove',
      ),
      const SavedSearchAlert(
        id: 'saved-2',
        label: 'Pets · Cedar Lane',
        category: ItemCategory.pets,
        neighbourhood: 'Cedar Lane',
      ),
    ]);

    _notifications.addAll([
      const AppNotification(
        id: 'notif-msg-1',
        type: NotificationType.newMessage,
        title: 'New message from Ananya R.',
        body:
            'About "Silver keyring with green lanyard": left at Maple Park north security booth.',
        timestampLabel: '10m ago',
        relatedItemId: 'item-101',
        relatedConversationId: 'chat-item-101',
      ),
      const AppNotification(
        id: 'notif-match-1',
        type: NotificationType.possibleMatch,
        title: 'Possible match near Maple Grove',
        body:
            'A newly found keyring matches recent lost key reports in your 1 km circle.',
        timestampLabel: '18m ago',
        relatedItemId: 'item-101',
      ),
      const AppNotification(
        id: 'notif-saved-1',
        type: NotificationType.savedSearch,
        title: 'Saved search alert: Keys · Maple Grove',
        body:
            'New report "Silver keyring with green lanyard" matches your saved search.',
        timestampLabel: '18m ago',
        relatedItemId: 'item-101',
      ),
      const AppNotification(
        id: 'notif-update-1',
        type: NotificationType.reportUpdate,
        title: 'Report resolved: Wireless earbuds',
        body:
            'Dev K. marked "Wireless earbuds in white charging case" as Reunited.',
        timestampLabel: 'Yesterday',
        isRead: true,
        relatedItemId: 'item-104',
      ),
      const AppNotification(
        id: 'notif-comm-1',
        type: NotificationType.communityAnnouncement,
        title: 'Maple Grove Community Desk Hours',
        body:
            'Neighbourhood Library lost & found drop-off is open daily 9 AM – 7 PM.',
        timestampLabel: '2d ago',
        isRead: true,
      ),
    ]);
  }

  final List<AppNotification> _notifications = [];
  final List<SavedSearchAlert> _savedSearches = [];

  List<AppNotification> get notifications =>
      List<AppNotification>.unmodifiable(_notifications);

  List<SavedSearchAlert> get savedSearches =>
      List<SavedSearchAlert>.unmodifiable(_savedSearches);

  int get unreadCount =>
      _notifications.where((item) => !item.isRead).length;

  void markRead(String notificationId) {
    final index =
        _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllRead() {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void addSavedSearch({
    required String label,
    String keyword = '',
    ItemCategory category = ItemCategory.all,
    String neighbourhood = '',
  }) {
    _savedSearches.insert(
      0,
      SavedSearchAlert(
        id: 'saved-${DateTime.now().microsecondsSinceEpoch}',
        label: label,
        keyword: keyword,
        category: category,
        neighbourhood: neighbourhood,
      ),
    );
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif-saved-created-${DateTime.now().microsecondsSinceEpoch}',
        type: NotificationType.savedSearch,
        title: 'Saved search created: $label',
        body: 'We will notify you when matching reports are posted nearby.',
        timestampLabel: 'Just now',
      ),
    );
    notifyListeners();
  }

  void removeSavedSearch(String id) {
    _savedSearches.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void notifyNewMessage({
    required String senderName,
    required String itemTitle,
    required String conversationId,
    required String itemId,
  }) {
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif-msg-${DateTime.now().microsecondsSinceEpoch}',
        type: NotificationType.newMessage,
        title: 'Secure message sent for $itemTitle',
        body: 'Active thread with $senderName. Private contact details stay hidden.',
        timestampLabel: 'Just now',
        relatedItemId: itemId,
        relatedConversationId: conversationId,
      ),
    );
    notifyListeners();
  }

  void notifyReportPublished(
    ItemReport newItem,
    List<ItemReport> existingItems,
  ) {
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif-pub-${DateTime.now().microsecondsSinceEpoch}',
        type: NotificationType.reportUpdate,
        title:
            'Published ${newItem.type == ReportType.lost ? 'Lost' : 'Found'} report',
        body: '"${newItem.title}" is now live in ${newItem.neighbourhood}.',
        timestampLabel: 'Just now',
        relatedItemId: newItem.id,
      ),
    );

    // Check saved searches
    for (final saved in _savedSearches) {
      if (saved.matches(newItem)) {
        _notifications.insert(
          0,
          AppNotification(
            id: 'notif-ss-${DateTime.now().microsecondsSinceEpoch}-${saved.id}',
            type: NotificationType.savedSearch,
            title: 'Saved search match: ${saved.label}',
            body: '"${newItem.title}" matches your saved neighbourhood alert.',
            timestampLabel: 'Just now',
            relatedItemId: newItem.id,
          ),
        );
      }
    }

    // Smart match detection comparing category, keywords, location, color, date & description
    final matches = ItemMatcher.findMatchesForItem(newItem, existingItems);
    if (matches.isNotEmpty) {
      final best = matches.first;
      final candidate = best.otherItemFor(newItem.id);
      final reasonPreview = best.reasons.take(2).join(' · ');
      _notifications.insert(
        0,
        AppNotification(
          id: 'notif-match-${DateTime.now().microsecondsSinceEpoch}',
          type: NotificationType.possibleMatch,
          title: '${best.scorePercent}% possible match in ${newItem.category.label}',
          body: '"${newItem.title}" may match "${candidate.title}" ($reasonPreview).',
          timestampLabel: 'Just now',
          relatedItemId: candidate.id,
        ),
      );
    }

    notifyListeners();
  }

  void notifyReportResolved(ItemReport item) {
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif-res-${DateTime.now().microsecondsSinceEpoch}',
        type: NotificationType.reportUpdate,
        title: 'Report resolved: ${item.title}',
        body: 'Status updated to Reunited on the ${item.neighbourhood} board.',
        timestampLabel: 'Just now',
        relatedItemId: item.id,
      ),
    );
    notifyListeners();
  }
}
