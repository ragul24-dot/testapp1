import 'package:material_ui/material_ui.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../items/domain/item_model.dart';
import '../application/trust_controller.dart';

/// Opens a modal sheet allowing neighbours to flag suspicious or unsafe posts.
Future<({SuspiciousReportReason reason, String note})?> showReportSuspiciousSheet(
  BuildContext context, {
  required ItemReport item,
}) {
  return showModalBottomSheet<({SuspiciousReportReason reason, String note})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReportSuspiciousSheet(item: item),
  );
}

class _ReportSuspiciousSheet extends StatefulWidget {
  const _ReportSuspiciousSheet({required this.item});

  final ItemReport item;

  @override
  State<_ReportSuspiciousSheet> createState() => _ReportSuspiciousSheetState();
}

class _ReportSuspiciousSheetState extends State<_ReportSuspiciousSheet> {
  SuspiciousReportReason _reason = SuspiciousReportReason.spamOrMisleading;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Report suspicious post',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Flag "${widget.item.title}" for community moderation review.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                RadioGroup<SuspiciousReportReason>(
                  groupValue: _reason,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _reason = value);
                    }
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final reason in SuspiciousReportReason.values)
                        RadioListTile<SuspiciousReportReason>(
                          value: reason,
                          contentPadding: EdgeInsets.zero,
                          title: Text(reason.label),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                FindoraTextField(
                  label: 'Additional context (optional)',
                  controller: _noteController,
                  hintText: 'Share why this post looks suspicious',
                  maxLines: 2,
                ),
                const SizedBox(height: AppSpacing.md),
                FindoraButton(
                  label: 'Submit Report Flag',
                  icon: Icons.flag_outlined,
                  fullWidth: true,
                  onPressed: () {
                    Navigator.of(context).pop((
                      reason: _reason,
                      note: _noteController.text.trim(),
                    ));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
