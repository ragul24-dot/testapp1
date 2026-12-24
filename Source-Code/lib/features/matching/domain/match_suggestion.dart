import 'package:material_ui/material_ui.dart';

import '../../items/domain/item_model.dart';

/// Confidence tier derived from multi-factor match score.
enum MatchConfidence {
  high('High match'),
  strong('Strong match'),
  possible('Possible match');

  const MatchConfidence(this.label);

  final String label;
}

/// Ranked comparison result pairing a Lost report with a candidate Found report.
@immutable
class MatchSuggestion {
  const MatchSuggestion({
    required this.lostItem,
    required this.foundItem,
    required this.scorePercent,
    required this.confidence,
    required this.reasons,
    required this.factorScores,
  });

  final ItemReport lostItem;
  final ItemReport foundItem;
  final int scorePercent;
  final MatchConfidence confidence;
  final List<String> reasons;

  /// Breakdown across category, keywords, location, color, date, and description.
  final Map<String, int> factorScores;

  ItemReport otherItemFor(String itemId) {
    return lostItem.id == itemId ? foundItem : lostItem;
  }
}
