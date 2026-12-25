import 'package:material_ui/material_ui.dart';

/// Folders for organizing bookmarked neighbourhood reports.
enum SavedFolder {
  watching('Watching closely', Icons.visibility_outlined),
  possibleMatches('Possible matches', Icons.auto_awesome_outlined),
  followUp('Follow up later', Icons.schedule_outlined);

  const SavedFolder(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Metadata for a user-bookmarked report in Findora.
@immutable
class SavedReportEntry {
  const SavedReportEntry({
    required this.itemId,
    required this.folder,
    required this.savedAtOrder,
    this.savedAtLabel = 'Saved just now',
  });

  final String itemId;
  final SavedFolder folder;
  final int savedAtOrder;
  final String savedAtLabel;

  SavedReportEntry copyWith({
    SavedFolder? folder,
    String? savedAtLabel,
  }) {
    return SavedReportEntry(
      itemId: itemId,
      folder: folder ?? this.folder,
      savedAtOrder: savedAtOrder,
      savedAtLabel: savedAtLabel ?? this.savedAtLabel,
    );
  }
}
