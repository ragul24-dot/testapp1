import 'package:material_ui/material_ui.dart';

import '../../items/domain/item_model.dart';
import '../domain/saved_report_entry.dart';

/// Manages bookmarked reports, folder organization, and removal.
class SavedReportsController extends ChangeNotifier {
  SavedReportsController({List<SavedReportEntry>? initialEntries}) {
    if (initialEntries != null) {
      _entries.addAll(initialEntries);
      _counter = initialEntries.length;
    } else {
      _entries.add(
        const SavedReportEntry(
          itemId: 'item-102',
          folder: SavedFolder.watching,
          savedAtOrder: 1,
          savedAtLabel: 'Saved earlier',
        ),
      );
      _counter = 1;
    }
  }

  final List<SavedReportEntry> _entries = [];
  int _counter = 0;

  List<SavedReportEntry> get entries => List<SavedReportEntry>.unmodifiable(_entries);

  int get count => _entries.length;

  bool isSaved(String itemId) =>
      _entries.any((entry) => entry.itemId == itemId);

  SavedReportEntry? entryFor(String itemId) {
    for (final entry in _entries) {
      if (entry.itemId == itemId) return entry;
    }
    return null;
  }

  int countInFolder(SavedFolder folder) =>
      _entries.where((entry) => entry.folder == folder).length;

  bool toggleSaved(
    String itemId, {
    SavedFolder folder = SavedFolder.watching,
  }) {
    final existingIndex =
        _entries.indexWhere((entry) => entry.itemId == itemId);
    if (existingIndex != -1) {
      _entries.removeAt(existingIndex);
      notifyListeners();
      return false;
    }

    _counter++;
    _entries.insert(
      0,
      SavedReportEntry(
        itemId: itemId,
        folder: folder,
        savedAtOrder: _counter,
      ),
    );
    notifyListeners();
    return true;
  }

  void restoreEntry(SavedReportEntry entry) {
    if (isSaved(entry.itemId)) return;
    _entries.insert(0, entry);
    notifyListeners();
  }

  void moveToFolder(String itemId, SavedFolder folder) {
    final index = _entries.indexWhere((entry) => entry.itemId == itemId);
    if (index == -1 || _entries[index].folder == folder) return;
    _entries[index] = _entries[index].copyWith(folder: folder);
    notifyListeners();
  }

  void removeSaved(String itemId) {
    final before = _entries.length;
    _entries.removeWhere((entry) => entry.itemId == itemId);
    if (_entries.length != before) {
      notifyListeners();
    }
  }

  void clearAll() {
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }

  /// Resolves saved entries against live [allItems] filtered by optional [folder].
  List<({SavedReportEntry entry, ItemReport item})> resolveItems(
    List<ItemReport> allItems, {
    SavedFolder? folder,
  }) {
    final byId = {for (final item in allItems) item.id: item};
    final results = <({SavedReportEntry entry, ItemReport item})>[];

    for (final entry in _entries) {
      if (folder != null && entry.folder != folder) continue;
      final matched = byId[entry.itemId];
      if (matched != null) {
        results.add((entry: entry, item: matched));
      }
    }
    return results;
  }
}
