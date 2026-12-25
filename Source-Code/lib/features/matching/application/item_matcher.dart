import 'dart:math' as math;

import '../../items/domain/item_model.dart';
import '../../location/application/location_service.dart';
import '../domain/match_suggestion.dart';

/// Compares Lost and Found reports across category, keywords, location,
/// color, date, and description to suggest ranked possible matches.
abstract final class ItemMatcher {
  static const int defaultMinScore = 35;

  static const Set<String> _stopWords = {
    'the',
    'and',
    'for',
    'with',
    'near',
    'from',
    'this',
    'that',
    'into',
    'left',
    'lost',
    'found',
    'item',
    'around',
    'very',
    'small',
    'wearing',
  };

  static const Set<String> _colorLexicon = {
    'black',
    'white',
    'silver',
    'grey',
    'gray',
    'red',
    'blue',
    'green',
    'orange',
    'yellow',
    'brown',
    'tan',
    'gold',
    'brass',
    'pink',
    'purple',
    'teal',
  };

  /// Scores one [lostItem] against one [foundItem] on a 0..100 scale.
  static MatchSuggestion? evaluatePair(
    ItemReport a,
    ItemReport b, {
    int minScore = defaultMinScore,
  }) {
    if (a.type == b.type) return null;
    if (a.isArchived || b.isArchived) return null;
    if (a.status == ReportStatus.reunited || b.status == ReportStatus.reunited) {
      return null;
    }

    final lost = a.type == ReportType.lost ? a : b;
    final found = a.type == ReportType.found ? a : b;

    final reasons = <String>[];
    final factors = <String, int>{};

    // 1. Category (max 25)
    final categoryScore = lost.category == found.category ? 25 : 0;
    factors['category'] = categoryScore;
    if (categoryScore > 0) {
      reasons.add('Same category (${lost.category.label})');
    }

    // 2. Keywords in title (max 20)
    final lostTitleTokens = _tokenize(lost.title);
    final foundTitleTokens = _tokenize(found.title);
    final sharedTitleTokens = lostTitleTokens.intersection(foundTitleTokens);
    final titleOverlapRatio = _overlapRatio(lostTitleTokens, foundTitleTokens);
    final keywordScore = (titleOverlapRatio * 20).round().clamp(0, 20);
    factors['keywords'] = keywordScore;
    if (sharedTitleTokens.isNotEmpty) {
      final preview = sharedTitleTokens.take(2).join(', ');
      reasons.add('Keywords: $preview');
    }

    // 3. Location proximity / neighbourhood / landmark (max 20)
    final locationScore = _scoreLocation(lost, found);
    factors['location'] = locationScore;
    if (locationScore >= 14) {
      reasons.add('Near ${lost.neighbourhood}');
    } else if (locationScore >= 8) {
      reasons.add('Nearby area');
    }

    // 4. Color attributes (max 15)
    final lostColors = _extractColors(lost);
    final foundColors = _extractColors(found);
    final sharedColors = lostColors.intersection(foundColors);
    final colorScore = sharedColors.isNotEmpty ? 15 : 0;
    factors['color'] = colorScore;
    if (sharedColors.isNotEmpty) {
      reasons.add('Color: ${sharedColors.join(', ')}');
    }

    // 5. Date proximity (max 10)
    final dateScore = _scoreDate(lost, found);
    factors['date'] = dateScore;
    if (dateScore == 10) {
      reasons.add('Same day');
    } else if (dateScore >= 7) {
      reasons.add('Within 2 days');
    }

    // 6. Description & notes similarity (max 10)
    final lostDescTokens = _tokenize(
      '${lost.description} ${lost.additionalNotes ?? ''}',
    );
    final foundDescTokens = _tokenize(
      '${found.description} ${found.storageDetails ?? ''} ${found.additionalNotes ?? ''}',
    );
    final descRatio = _overlapRatio(lostDescTokens, foundDescTokens);
    final descScore = (descRatio * 10).round().clamp(0, 10);
    factors['description'] = descScore;
    if (descScore >= 4) {
      reasons.add('Matching description');
    }

    final totalScore = (categoryScore +
            keywordScore +
            locationScore +
            colorScore +
            dateScore +
            descScore)
        .clamp(0, 100);

    // Require at least one item-intrinsic signal (category, keyword, or color)
    if (categoryScore == 0 && keywordScore == 0 && colorScore == 0) {
      return null;
    }

    if (totalScore < minScore) return null;

    final confidence = totalScore >= 70
        ? MatchConfidence.high
        : totalScore >= 50
            ? MatchConfidence.strong
            : MatchConfidence.possible;

    return MatchSuggestion(
      lostItem: lost,
      foundItem: found,
      scorePercent: totalScore,
      confidence: confidence,
      reasons: reasons,
      factorScores: factors,
    );
  }

  /// Returns ranked possible matches for [target] among [allItems].
  static List<MatchSuggestion> findMatchesForItem(
    ItemReport target,
    List<ItemReport> allItems, {
    int minScore = defaultMinScore,
  }) {
    final matches = <MatchSuggestion>[];
    for (final candidate in allItems) {
      if (candidate.id == target.id) continue;
      final suggestion = evaluatePair(target, candidate, minScore: minScore);
      if (suggestion != null) {
        matches.add(suggestion);
      }
    }
    matches.sort((a, b) => b.scorePercent.compareTo(a.scorePercent));
    return matches;
  }

  /// Returns all ranked Lost <-> Found match pairs across [allItems].
  static List<MatchSuggestion> findAllMatches(
    List<ItemReport> allItems, {
    int minScore = defaultMinScore,
  }) {
    final lostItems = allItems
        .where((i) => i.type == ReportType.lost && i.status == ReportStatus.open)
        .toList();
    final foundItems = allItems
        .where(
          (i) => i.type == ReportType.found && i.status == ReportStatus.open,
        )
        .toList();

    final suggestions = <MatchSuggestion>[];
    for (final lost in lostItems) {
      for (final found in foundItems) {
        final match = evaluatePair(lost, found, minScore: minScore);
        if (match != null) {
          suggestions.add(match);
        }
      }
    }
    suggestions.sort((a, b) => b.scorePercent.compareTo(a.scorePercent));
    return suggestions;
  }

  static int _scoreLocation(ItemReport lost, ItemReport found) {
    var score = 0;
    if (lost.neighbourhood.trim().toLowerCase() ==
        found.neighbourhood.trim().toLowerCase()) {
      score += 12;
    }

    final lostLandmarkTokens = _tokenize(lost.landmark);
    final foundLandmarkTokens = _tokenize(found.landmark);
    if (lostLandmarkTokens.intersection(foundLandmarkTokens).isNotEmpty) {
      score += 8;
    }

    if (lost.location != null && found.location != null) {
      final meters = LocationService.distanceMetersBetween(
        lost.location!.displayLatitude,
        lost.location!.displayLongitude,
        found.location!.displayLatitude,
        found.location!.displayLongitude,
      );
      if (meters <= 400) {
        score = math.max(score, 20);
      } else if (meters <= 1000) {
        score = math.max(score, 14);
      } else if (meters <= 2000) {
        score = math.max(score, 8);
      }
    }

    return score.clamp(0, 20);
  }

  static int _scoreDate(ItemReport lost, ItemReport found) {
    final lostDate = _parseDate(lost.eventDateLabel);
    final foundDate = _parseDate(found.eventDateLabel);
    if (lostDate != null && foundDate != null) {
      final diff = lostDate.difference(foundDate).inDays.abs();
      if (diff == 0) return 10;
      if (diff <= 2) return 7;
      if (diff <= 7) return 4;
      return 0;
    }
    if (lost.timeAgo.contains('ago') && found.timeAgo.contains('ago')) {
      return 8;
    }
    return 0;
  }

  static Set<String> _extractColors(ItemReport item) {
    final tokens = _tokenize(
      '${item.title} ${item.description} ${item.additionalNotes ?? ''}',
    );
    return tokens.intersection(_colorLexicon);
  }

  static Set<String> _tokenize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.length >= 3 && !_stopWords.contains(word))
        .toSet();
  }

  static double _overlapRatio(Set<String> a, Set<String> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final shared = a.intersection(b).length;
    final denominator = math.min(a.length, b.length);
    return denominator == 0 ? 0 : shared / denominator;
  }

  static DateTime? _parseDate(String? label) {
    if (label == null || label.trim().isEmpty) return null;
    const months = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };

    final parts = label.replaceAll(',', '').trim().split(RegExp(r'\s+'));
    if (parts.length != 3) return null;
    final month = months[parts[0].toLowerCase()];
    final day = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (month == null || day == null || year == null) return null;
    return DateTime(year, month, day);
  }
}
