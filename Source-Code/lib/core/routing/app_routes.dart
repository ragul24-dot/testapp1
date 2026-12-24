import '../../features/items/domain/item_model.dart';

/// Named route constants used across Findora.
abstract final class AppRoutes {
  static const String home = '/';
  static const String report = '/report';
  static const String itemDetail = '/item-detail';
}

/// Typed navigation payload for [AppRoutes.itemDetail].
class ItemDetailArgs {
  const ItemDetailArgs({required this.item});

  final ItemReport item;
}
