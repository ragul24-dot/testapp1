import 'package:material_ui/material_ui.dart';

import '../../items/domain/item_model.dart';
import '../domain/chat_models.dart';
import 'chat_privacy_guard.dart';

/// Manages privacy-preserving in-app conversations anchored to item reports.
class MessagingController extends ChangeNotifier {
  MessagingController() {
    _conversations.add(
      const ChatConversation(
        id: 'chat-item-101',
        itemId: 'item-101',
        itemTitle: 'Silver keyring with green lanyard',
        itemType: ReportType.found,
        itemStatus: ReportStatus.open,
        otherPartyName: 'Ananya R.',
        neighbourhood: 'Maple Grove',
        unreadCount: 1,
        messages: [
          ChatMessage(
            id: 'msg-1',
            senderName: 'Ananya R.',
            isFromCurrentUser: false,
            text:
                'Hi neighbour! I left the keys at the Maple Park north security booth for safe keeping.',
            timestampLabel: '10m ago',
          ),
        ],
      ),
    );
  }

  final List<ChatConversation> _conversations = [];

  List<ChatConversation> get conversations =>
      List<ChatConversation>.unmodifiable(_conversations);

  int get totalUnreadCount =>
      _conversations.fold(0, (sum, conv) => sum + conv.unreadCount);

  ChatConversation? findById(String conversationId) {
    for (final conv in _conversations) {
      if (conv.id == conversationId) return conv;
    }
    return null;
  }

  ChatConversation openOrCreateConversation({
    required ItemReport item,
    required String currentUserName,
    String? initialMessage,
  }) {
    final existingIndex =
        _conversations.indexWhere((conv) => conv.itemId == item.id);

    late ChatConversation target;
    if (existingIndex != -1) {
      target = _conversations[existingIndex].copyWith(unreadCount: 0);
      _conversations[existingIndex] = target;
    } else {
      target = ChatConversation(
        id: 'chat-${item.id}',
        itemId: item.id,
        itemTitle: item.title,
        itemType: item.type,
        itemStatus: item.status,
        otherPartyName: item.reporterName,
        neighbourhood: item.neighbourhood,
        messages: const [],
      );
      _conversations.insert(0, target);
    }

    if (initialMessage != null && initialMessage.trim().isNotEmpty) {
      sendMessage(
        conversationId: target.id,
        senderName: currentUserName,
        rawText: initialMessage,
      );
      target = findById(target.id)!;
    } else {
      notifyListeners();
    }

    return target;
  }

  void sendMessage({
    required String conversationId,
    required String senderName,
    required String rawText,
  }) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return;

    final index =
        _conversations.indexWhere((conv) => conv.id == conversationId);
    if (index == -1) return;

    final sanitized = ChatPrivacyGuard.sanitize(trimmed);
    final newMessage = ChatMessage(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      senderName: senderName,
      isFromCurrentUser: true,
      text: sanitized.sanitizedText,
      timestampLabel: 'Just now',
      wasRedacted: sanitized.wasRedacted,
    );

    final current = _conversations[index];
    final updated = current.copyWith(
      messages: [...current.messages, newMessage],
      unreadCount: 0,
    );
    _conversations.removeAt(index);
    _conversations.insert(0, updated);
    notifyListeners();
  }

  void markAsRead(String conversationId) {
    final index =
        _conversations.indexWhere((conv) => conv.id == conversationId);
    if (index == -1 || _conversations[index].unreadCount == 0) return;
    _conversations[index] = _conversations[index].copyWith(unreadCount: 0);
    notifyListeners();
  }

  void syncItemStatus(ItemReport updatedItem) {
    final index =
        _conversations.indexWhere((conv) => conv.itemId == updatedItem.id);
    if (index == -1) return;
    _conversations[index] = _conversations[index].copyWith(
      itemStatus: updatedItem.status,
    );
    notifyListeners();
  }
}
