import 'package:material_ui/material_ui.dart';

import '../../features/items/domain/item_model.dart';
import '../theme/app_spacing.dart';

/// Reusable horizontal filter chip for item categories.
class CategoryFilterChip extends StatelessWidget {
  const CategoryFilterChip({
    super.key,
    required this.category,
    required this.selected,
    required this.onSelected,
  });

  final ItemCategory category;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FilterChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      avatar: Icon(
        category.icon,
        size: AppSizes.iconSm,
        color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
      ),
      label: Text(category.label),
      selectedColor: scheme.primaryContainer,
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
    );
  }
}
