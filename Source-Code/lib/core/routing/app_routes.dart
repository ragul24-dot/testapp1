import '../../features/items/domain/item_model.dart';

/// Named route constants used across Findora.
abstract final class AppRoutes {
  static const String home = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String report = '/report';
  static const String itemDetail = '/item-detail';
  static const String chatThread = '/chat-thread';
  static const String matches = '/matches';
  static const String savedReports = '/saved-reports';
  static const String myReports = '/my-reports';
  static const String adminDashboard = '/admin-dashboard';
}

/// Typed navigation payload for [AppRoutes.itemDetail].
class ItemDetailArgs {
  const ItemDetailArgs({required this.item});

  final ItemReport item;
}

/// Typed navigation payload for [AppRoutes.chatThread].
class ChatThreadArgs {
  const ChatThreadArgs({required this.conversationId});

  final String conversationId;
}
