import '../../items/domain/item_model.dart';

/// Single message inside a Findora secure in-app conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.isFromCurrentUser,
    required this.text,
    required this.timestampLabel,
    this.wasRedacted = false,
  });

  final String id;
  final String senderName;
  final bool isFromCurrentUser;
  final String text;
  final String timestampLabel;
  final bool wasRedacted;
}

/// Item-scoped conversation thread keeping private contact details hidden.
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.itemId,
    required this.itemTitle,
    required this.itemType,
    required this.itemStatus,
    required this.otherPartyName,
    required this.neighbourhood,
    required this.messages,
    this.unreadCount = 0,
  });

  final String id;
  final String itemId;
  final String itemTitle;
  final ReportType itemType;
  final ReportStatus itemStatus;
  final String otherPartyName;
  final String neighbourhood;
  final List<ChatMessage> messages;
  final int unreadCount;

  ChatMessage? get lastMessage => messages.isNotEmpty ? messages.last : null;

  ChatConversation copyWith({
    ReportStatus? itemStatus,
    List<ChatMessage>? messages,
    int? unreadCount,
  }) {
    return ChatConversation(
      id: id,
      itemId: itemId,
      itemTitle: itemTitle,
      itemType: itemType,
      itemStatus: itemStatus ?? this.itemStatus,
      otherPartyName: otherPartyName,
      neighbourhood: neighbourhood,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
