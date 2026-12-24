import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../items/domain/item_model.dart';

/// Mobile-first form screen for submitting a lost or found neighbourhood report.
class ReportItemScreen extends StatefulWidget {
  const ReportItemScreen({
    super.key,
    required this.onReportSubmitted,
    this.initialReportType = ReportType.lost,
    this.neighbourhood = 'Maple Grove',
    this.reporterName = 'You',
  });

  final ValueChanged<ItemReport> onReportSubmitted;
  final ReportType initialReportType;
  final String neighbourhood;
  final String reporterName;

  @override
  State<ReportItemScreen> createState() => _ReportItemScreenState();
}

class _ReportItemScreenState extends State<ReportItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _descriptionController = TextEditingController();

  late ReportType _reportType;
  ItemCategory _category = ItemCategory.keys;

  @override
  void initState() {
    super.initState();
    _reportType = widget.initialReportType;
  }

  @override
  void didUpdateWidget(covariant ReportItemScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialReportType != widget.initialReportType) {
      _reportType = widget.initialReportType;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _landmarkController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final selectableCategories = ItemCategory.values
        .where((category) => category != ItemCategory.all)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: ResponsiveContainer(
        maxWidth: AppBreakpoints.formMaxWidth,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Post a report', style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Share clear details so neighbours nearby can help.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Report type', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ReportType>(
                  segments: const [
                    ButtonSegment(
                      value: ReportType.lost,
                      label: Text('Lost item', overflow: TextOverflow.ellipsis),
                      icon: Icon(Icons.search_outlined),
                    ),
                    ButtonSegment(
                      value: ReportType.found,
                      label: Text('Found item', overflow: TextOverflow.ellipsis),
                      icon: Icon(Icons.volunteer_activism_outlined),
                    ),
                  ],
                  selected: <ReportType>{_reportType},
                  onSelectionChanged: (selected) {
                    setState(() => _reportType = selected.first);
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Category', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: selectableCategories.map((category) {
                  return ChoiceChip(
                    avatar: Icon(category.icon, size: AppSizes.iconSm),
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              FindoraTextField(
                label: 'Item title',
                controller: _titleController,
                hintText: 'e.g. Blue canvas backpack',
                prefixIcon: Icons.label_outline,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().length < 3) {
                    return 'Enter a short item title (at least 3 characters).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              FindoraTextField(
                label: 'Neighbourhood or landmark',
                controller: _landmarkController,
                hintText: 'e.g. Maple Park bench near east gate',
                prefixIcon: Icons.location_on_outlined,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Add where it was last seen or found.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              FindoraTextField(
                label: 'Helpful details',
                controller: _descriptionController,
                hintText: 'Color, distinguishing marks, or safe drop-off note',
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().length < 8) {
                    return 'Add a few details so neighbours can recognize it.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              FindoraButton(
                label: 'Publish to Neighbourhood',
                icon: Icons.send_outlined,
                fullWidth: true,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final newItem = ItemReport(
      id: 'item-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _reportType,
      status: ReportStatus.open,
      category: _category,
      neighbourhood: widget.neighbourhood,
      landmark: _landmarkController.text.trim(),
      distanceLabel: 'Just nearby',
      timeAgo: 'Just now',
      reporterName: widget.reporterName,
    );

    widget.onReportSubmitted(newItem);
    _titleController.clear();
    _landmarkController.clear();
    _descriptionController.clear();
  }
}
