import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../items/domain/item_model.dart';
import '../../location/application/location_service.dart';
import '../../location/domain/neighbourhood_location.dart';
import '../../location/presentation/widgets/interactive_location_map.dart';
import '../../location/presentation/widgets/location_picker_sheet.dart';
import '../domain/report_photo.dart';
import 'widgets/photo_upload_picker.dart';

/// Mobile-first form screen for submitting a lost or found neighbourhood report.
class ReportItemScreen extends StatefulWidget {
  const ReportItemScreen({
    super.key,
    required this.onReportSubmitted,
    this.editingItem,
    this.initialReportType = ReportType.lost,
    this.neighbourhood = 'Maple Grove',
    this.reporterName = 'You',
    this.defaultContactPreference = ContactPreference.inAppChat,
    this.defaultPrivacyMode = LocationPrivacyMode.approximateZone,
  });

  final ValueChanged<ItemReport> onReportSubmitted;
  final ItemReport? editingItem;
  final ReportType initialReportType;
  final String neighbourhood;
  final String reporterName;
  final ContactPreference defaultContactPreference;
  final LocationPrivacyMode defaultPrivacyMode;

  @override
  State<ReportItemScreen> createState() => _ReportItemScreenState();
}

class _ReportItemScreenState extends State<ReportItemScreen> {
  static const List<String> _storagePresets = [
    'With me (safe custody)',
    'Front desk / Reception',
    'Security booth',
    'Local lost & found desk',
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _storageController = TextEditingController();
  final _contactDetailController = TextEditingController();
  final _notesController = TextEditingController();

  late ReportType _reportType;
  ItemCategory _category = ItemCategory.keys;
  final List<ReportPhoto> _photos = [];
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  ContactPreference _contactPreference = ContactPreference.inAppChat;
  NeighbourhoodLocation _selectedLocation =
      LocationService.currentUserLocation;
  bool _hasCustomMapSelection = false;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingItem;
    if (editing != null) {
      _reportType = editing.type;
      _category = editing.category == ItemCategory.all
          ? ItemCategory.other
          : editing.category;
      _titleController.text = editing.title;
      _descriptionController.text = editing.description;
      _landmarkController.text = editing.landmark;
      _storageController.text = editing.storageDetails ?? '';
      _contactDetailController.text = editing.contactDetail ?? '';
      _notesController.text = editing.additionalNotes ?? '';
      _photos.addAll(editing.photos);
      _contactPreference = editing.contactPreference;
      if (editing.location != null) {
        _selectedLocation = editing.location!;
        _hasCustomMapSelection = true;
      }
    } else {
      _reportType = widget.initialReportType;
      _contactPreference = widget.defaultContactPreference;
      _selectedLocation = LocationService.currentUserLocation.copyWith(
        neighbourhood: widget.neighbourhood,
        privacyMode: widget.defaultPrivacyMode,
      );
    }
  }

  @override
  void didUpdateWidget(covariant ReportItemScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.editingItem == null &&
        oldWidget.initialReportType != widget.initialReportType) {
      _reportType = widget.initialReportType;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _landmarkController.dispose();
    _storageController.dispose();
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
                widget.editingItem != null
                    ? 'Edit report'
                    : (isLost ? 'Report a lost item' : 'Report a found item'),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                isLost
                    ? 'Share clear details so neighbours nearby can help spot your item.'
                    : 'Share where you found it and how it is safely stored so the owner can claim it.',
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
                hintText: isLost
                    ? 'e.g. Blue canvas backpack'
                    : 'e.g. House keys with brass tag',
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
                hintText: isLost
                    ? 'Color, brand, size, or distinguishing marks'
                    : 'Visible traits (keep private details hidden for verification)',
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
                photos: _photos,
                onPhotosAdded: (added) {
                  setState(() => _photos.addAll(added));
                },
                onPhotoRemoved: (photoId) {
                  setState(() {
                    _photos.removeWhere((photo) => photo.id == photoId);
                  });
                },
              ),
              const SizedBox(height: AppSpacing.md),
              FindoraTextField(
                label: isLost ? 'Last seen location' : 'Found location',
                controller: _landmarkController,
                hintText: isLost
                    ? 'e.g. Maple Park bench near east gate'
                    : 'e.g. Corner Café patio table #2',
                prefixIcon: Icons.location_on_outlined,
                textInputAction: TextInputAction.next,
                onChanged: (value) {
                  setState(() {
                    _selectedLocation = _selectedLocation.copyWith(
                      addressLabel: value.trim().isEmpty
                          ? _selectedLocation.addressLabel
                          : value.trim(),
                    );
                  });
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return isLost
                        ? 'Enter where the item was last seen.'
                        : 'Enter where the item was found.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openMapPicker,
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text(
                        'Pick on map',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _useCurrentLocation,
                      icon: const Icon(Icons.my_location, size: 18),
                      label: const Text(
                        'Current location',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              if (_hasCustomMapSelection) ...[
                const SizedBox(height: AppSpacing.sm),
                InteractiveLocationMap(
                  location: _selectedLocation,
                  height: 132,
                  interactive: false,
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              Card(
                child: SwitchListTile(
                  value: _selectedLocation.isApproximate,
                  onChanged: (approximate) {
                    setState(() {
                      _selectedLocation = _selectedLocation.copyWith(
                        privacyMode: approximate
                            ? LocationPrivacyMode.approximateZone
                            : LocationPrivacyMode.exactLandmark,
                      );
                    });
                  },
                  title: const Text('Privacy-friendly location (~250 m)'),
                  subtitle: Text(
                    _selectedLocation.isApproximate
                        ? 'Hides exact spot; displays "${_selectedLocation.publicSummaryLabel}"'
                        : 'Shows exact landmark pin publicly',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (isLost)
                Row(
                  children: [
                    Expanded(
                      child: _PickerField(
                        label: 'Last seen date',
                        value: _formatDate(_selectedDate),
                        icon: Icons.calendar_today_outlined,
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _PickerField(
                        label: 'Last seen time',
                        value: _selectedTime.format(context),
                        icon: Icons.access_time_outlined,
                        onTap: _pickTime,
                      ),
                    ),
                  ],
                )
              else ...[
                _PickerField(
                  label: 'Found date',
                  value: _formatDate(_selectedDate),
                  icon: Icons.calendar_today_outlined,
                  onTap: _pickDate,
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Quick storage options', style: theme.textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _storagePresets.map((preset) {
                    final selected = _storageController.text.trim() == preset;
                    return ChoiceChip(
                      label: Text(preset),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _storageController.text = preset;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.sm),
                FindoraTextField(
                  label: 'Storage details',
                  controller: _storageController,
                  hintText:
                      'e.g. Held safely by me, or left at Maple Park security booth',
                  prefixIcon: Icons.inventory_2_outlined,
                  maxLines: 2,
                  validator: (value) {
                    if (!_reportType.isLost) {
                      if (value == null || value.trim().length < 5) {
                        return 'Describe where the found item is safely stored.';
                      }
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(
                isLost ? 'Contact preference' : 'Preferred contact method',
                style: theme.textTheme.labelLarge,
              ),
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
              if (isLost) ...[
                const SizedBox(height: AppSpacing.md),
                FindoraTextField(
                  label: 'Additional notes (optional)',
                  controller: _notesController,
                  hintText:
                      'Safe drop-off instructions, collar info, or reward note',
                  maxLines: 2,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FindoraButton(
                label: widget.editingItem != null
                    ? 'Save Changes'
                    : (isLost ? 'Submit Lost Report' : 'Submit Found Report'),
                icon: widget.editingItem != null
                    ? Icons.save_outlined
                    : Icons.send_outlined,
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

  Future<void> _openMapPicker() async {
    final picked = await showLocationPickerSheet(
      context,
      initialLocation: _selectedLocation,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedLocation = picked;
        _landmarkController.text = picked.addressLabel;
        _hasCustomMapSelection = true;
      });
    }
  }

  Future<void> _useCurrentLocation() async {
    final current = await LocationService.fetchCurrentLocation(
      privacyMode: _selectedLocation.privacyMode,
    );
    if (!mounted) return;
    setState(() {
      _selectedLocation = current;
      _landmarkController.text = current.addressLabel;
      _hasCustomMapSelection = true;
    });
  }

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

    final isLost = _reportType == ReportType.lost;
    final notes = _notesController.text.trim();
    final storage = _storageController.text.trim();
    final contact = _contactDetailController.text.trim();

    final effectiveLocation = _selectedLocation.copyWith(
      neighbourhood: _hasCustomMapSelection
          ? _selectedLocation.neighbourhood
          : widget.neighbourhood,
      addressLabel: _landmarkController.text.trim(),
    );

    final editing = widget.editingItem;
    final newItem = editing != null
        ? editing.copyWith(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            type: _reportType,
            category: _category,
            neighbourhood: effectiveLocation.neighbourhood,
            landmark: effectiveLocation.addressLabel,
            timeAgo: 'Edited just now',
            photoLabel: _photos.isNotEmpty
                ? _photos.first.fileName
                : editing.photoLabel,
            photos: List<ReportPhoto>.from(_photos),
            eventDateLabel: _formatDate(_selectedDate),
            eventTimeLabel: isLost ? _selectedTime.format(context) : null,
            contactPreference: _contactPreference,
            contactDetail:
                _needsContactDetail && contact.isNotEmpty ? contact : null,
            storageDetails: !isLost && storage.isNotEmpty ? storage : null,
            additionalNotes: isLost && notes.isNotEmpty ? notes : null,
            location: effectiveLocation,
          )
        : ItemReport(
            id: 'item-${DateTime.now().millisecondsSinceEpoch}',
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            type: _reportType,
            status: ReportStatus.open,
            lifecycle: ReportLifecycle.active,
            isOwnReport: true,
            category: _category,
            neighbourhood: effectiveLocation.neighbourhood,
            landmark: effectiveLocation.addressLabel,
            distanceLabel: 'Just nearby',
            timeAgo: 'Just now',
            reporterName: widget.reporterName,
            photoLabel: _photos.isNotEmpty ? _photos.first.fileName : null,
            photos: List<ReportPhoto>.from(_photos),
            eventDateLabel: _formatDate(_selectedDate),
            eventTimeLabel: isLost ? _selectedTime.format(context) : null,
            contactPreference: _contactPreference,
            contactDetail:
                _needsContactDetail && contact.isNotEmpty ? contact : null,
            storageDetails: !isLost && storage.isNotEmpty ? storage : null,
            additionalNotes: isLost && notes.isNotEmpty ? notes : null,
            location: effectiveLocation,
          );

    widget.onReportSubmitted(newItem);
    if (editing != null) return;
    _titleController.clear();
    _descriptionController.clear();
    _landmarkController.clear();
    _storageController.clear();
    _contactDetailController.clear();
    _notesController.clear();
    setState(() {
      _photos.clear();
      _contactPreference = ContactPreference.inAppChat;
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
      _selectedLocation = LocationService.currentUserLocation;
      _hasCustomMapSelection = false;
    });
  }
}

extension on ReportType {
  bool get isLost => this == ReportType.lost;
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
