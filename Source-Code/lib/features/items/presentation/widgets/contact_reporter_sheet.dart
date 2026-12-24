import 'package:material_ui/material_ui.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/item_model.dart';

/// Opens a mobile-first sheet to contact the report owner or finder safely.
Future<String?> showContactReporterSheet(
  BuildContext context, {
  required ItemReport item,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ContactReporterSheet(item: item),
  );
}

class _ContactReporterSheet extends StatefulWidget {
  const _ContactReporterSheet({required this.item});

  final ItemReport item;

  @override
  State<_ContactReporterSheet> createState() => _ContactReporterSheetState();
}

class _ContactReporterSheetState extends State<_ContactReporterSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(
      text: widget.item.type == ReportType.lost
          ? 'Hi ${widget.item.reporterName}, I think I spotted "${widget.item.title}" near ${widget.item.landmark}.'
          : 'Hi ${widget.item.reporterName}, I believe "${widget.item.title}" belongs to me and can verify details.',
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final item = widget.item;
    final contactSummary = item.contactDetail != null
        ? '${item.contactPreference.label} · ${item.contactDetail}'
        : item.contactPreference.label;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppBreakpoints.formMaxWidth),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contact ${item.reporterName}',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Preferred method: $contactSummary',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FindoraTextField(
                    label: 'Message',
                    controller: _messageController,
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().length < 5) {
                        return 'Write a short message (at least 5 characters).';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FindoraButton(
                    label: 'Send message',
                    icon: item.contactPreference.icon,
                    fullWidth: true,
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      Navigator.of(context).pop(_messageController.text.trim());
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
