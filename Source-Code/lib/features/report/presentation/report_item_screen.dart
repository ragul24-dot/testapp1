import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../items/domain/item_model.dart';
import 'widgets/photo_upload_picker.dart';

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
  final _descriptionController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _contactDetailController = TextEditingController();
  final _notesController = TextEditingController();

  late ReportType _reportType;
  ItemCategory _category = ItemCategory.keys;
  String? _photoLabel;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  ContactPreference _contactPreference = ContactPreference.inAppChat;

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
    _descriptionController.dispose();
    _landmarkController.dispose();
    _contactDetailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool get _needsContactDetail =>
      _contactPreference != ContactPreference.inAppChat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isLost = _reportType == ReportType.lost;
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
              Text(
                isLost ? 'Report a lost item' : 'Report a found item',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                isLost
                    ? 'Share clear details so neighbours nearby can help spot your item.'
                    : 'Share where and when you found it so the owner can claim it safely.',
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
                label: 'Description',
                controller: _descriptionController,
                hintText:
                    'Color, brand, size, or distinguishing marks',
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().length < 8) {
                    return 'Add a description (at least 8 characters) so neighbours recognize it.';
                  }
                  return null;
                },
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
              PhotoUploadPicker(
                category: _category,
                selectedPhotoLabel: _photoLabel,
                onPhotoSelected: (label) {
                  setState(() => _photoLabel = label);
                },
                onPhotoRemoved: () {
                  setState(() => _photoLabel = null);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              FindoraTextField(
                label: isLost ? 'Last seen location' : 'Found location',
                controller: _landmarkController,
                hintText: 'e.g. Maple Park bench near east gate',
                prefixIcon: Icons.location_on_outlined,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return isLost
                        ? 'Enter where the item was last seen.'
                        : 'Enter where the item was found.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _PickerField(
                      label: isLost ? 'Last seen date' : 'Found date',
                      value: _formatDate(_selectedDate),
                      icon: Icons.calendar_today_outlined,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _PickerField(
                      label: isLost ? 'Last seen time' : 'Found time',
                      value: _selectedTime.format(context),
                      icon: Icons.access_time_outlined,
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Contact preference', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: ContactPreference.values.map((pref) {
                  return ChoiceChip(
                    avatar: Icon(pref.icon, size: AppSizes.iconSm),
                    label: Text(pref.label),
                    selected: _contactPreference == pref,
                    onSelected: (_) {
                      setState(() => _contactPreference = pref);
                    },
                  );
                }).toList(),
              ),
              if (_needsContactDetail) ...[
                const SizedBox(height: AppSpacing.md),
                FindoraTextField(
                  label: _contactDetailLabel,
                  controller: _contactDetailController,
                  hintText: _contactDetailHint,
                  prefixIcon: _contactPreference.icon,
                  keyboardType: _contactPreference == ContactPreference.email
                      ? TextInputType.emailAddress
                      : TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Enter your ${_contactDetailLabel.toLowerCase()}.';
                    }
                    if (_contactPreference == ContactPreference.email &&
                        !trimmed.contains('@')) {
                      return 'Enter a valid email address.';
                    }
                    if ((_contactPreference == ContactPreference.phoneCall ||
                            _contactPreference == ContactPreference.smsText) &&
                        trimmed.length < 7) {
                      return 'Enter a valid phone number.';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              FindoraTextField(
                label: 'Additional notes (optional)',
                controller: _notesController,
                hintText:
                    'Safe drop-off instructions, collar info, or reward note',
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.lg),
              FindoraButton(
                label: isLost ? 'Submit Lost Report' : 'Submit Found Report',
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

  String get _contactDetailLabel => switch (_contactPreference) {
        ContactPreference.phoneCall => 'Phone number',
        ContactPreference.smsText => 'SMS / Text number',
        ContactPreference.email => 'Contact email',
        ContactPreference.inAppChat => 'Contact handle',
      };

  String get _contactDetailHint => switch (_contactPreference) {
        ContactPreference.phoneCall => 'e.g. +91 98765 43210',
        ContactPreference.smsText => 'e.g. +91 98765 43210',
        ContactPreference.email => 'e.g. neighbour@findora.app',
        ContactPreference.inAppChat => '',
      };

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final notes = _notesController.text.trim();
    final contact = _contactDetailController.text.trim();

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
      photoLabel: _photoLabel,
      eventDateLabel: _formatDate(_selectedDate),
      eventTimeLabel: _selectedTime.format(context),
      contactPreference: _contactPreference,
      contactDetail: _needsContactDetail && contact.isNotEmpty ? contact : null,
      additionalNotes: notes.isNotEmpty ? notes : null,
    );

    widget.onReportSubmitted(newItem);
    _titleController.clear();
    _descriptionController.clear();
    _landmarkController.clear();
    _contactDetailController.clear();
    _notesController.clear();
    setState(() {
      _photoLabel = null;
      _contactPreference = ContactPreference.inAppChat;
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
    });
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InputDecorator(
            decoration: InputDecoration(
              prefixIcon: Icon(icon),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm + 2,
              ),
            ),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Tap to change',
          style: theme.textTheme.labelSmall?.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }
}
