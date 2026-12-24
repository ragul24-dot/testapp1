import 'package:material_ui/material_ui.dart';

import '../../items/domain/item_model.dart';

/// Categories of Findora notifications.
enum NotificationType {
  newMessage('Messages', Icons.chat_bubble_outline),
  possibleMatch('Matches', Icons.auto_awesome_outlined),
  reportUpdate('Updates', Icons.update_outlined),
  savedSearch('Saved searches', Icons.bookmark_added_outlined),
  communityAnnouncement('Community', Icons.campaign_outlined);

  const NotificationType(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Saved search alert watched for newly posted neighbourhood matches.
@immutable
class SavedSearchAlert {
  const SavedSearchAlert({
    required this.id,
    required this.label,
    this.keyword = '',
    this.category = ItemCategory.all,
    this.neighbourhood = '',
  });

  final String id;
  final String label;
  final String keyword;
  final ItemCategory category;
  final String neighbourhood;

  bool matches(ItemReport item) {
    final kw = keyword.trim().toLowerCase();
    final matchesKeyword = kw.isEmpty ||
        item.title.toLowerCase().contains(kw) ||
        item.description.toLowerCase().contains(kw);
    final matchesCategory =
        category == ItemCategory.all || item.category == category;
    final area = neighbourhood.trim().toLowerCase();
    final matchesArea = area.isEmpty ||
        item.neighbourhood.toLowerCase().contains(area) ||
        item.landmark.toLowerCase().contains(area);
    return matchesKeyword && matchesCategory && matchesArea;
  }
}

/// Individual notification item displayed in Findora's Updates center.
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestampLabel,
    this.isRead = false,
    this.relatedItemId,
    this.relatedConversationId,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String timestampLabel;
  final bool isRead;
  final String? relatedItemId;
  final String? relatedConversationId;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      body: body,
      timestampLabel: timestampLabel,
      isRead: isRead ?? this.isRead,
      relatedItemId: relatedItemId,
      relatedConversationId: relatedConversationId,
    );
  }
}
