import 'package:material_ui/material_ui.dart';

import '../domain/item_model.dart';

enum FeedTypeFilter { all, lost, found }

enum FeedSortOrder { recent, nearest }

enum StatusFilter {
  all('All statuses', null),
  open('Open', ReportStatus.open),
  reunited('Reunited', ReportStatus.reunited);

  const StatusFilter(this.label, this.status);

  final String label;
  final ReportStatus? status;
}

enum DateRangeFilter {
  anyTime('Any time'),
  today('Today'),
  last7Days('Last 7 days');

  const DateRangeFilter(this.label);

  final String label;
}

enum DistanceRadiusFilter {
  anyDistance('Any distance', null),
  within250m('Within 250 m', 250),
  within500m('Within 500 m', 500),
  within1km('Within 1 km', 1000),
  within2km('Within 2 km', 2000);

  const DistanceRadiusFilter(this.label, this.maxMeters);

  final String label;
  final double? maxMeters;
}

/// Combined search and multi-criteria filter configuration for the Findora feed.
@immutable
class FeedFilter {
  const FeedFilter({
    this.keyword = '',
    this.type = FeedTypeFilter.all,
    this.category = ItemCategory.all,
    this.locationQuery = '',
    this.dateRange = DateRangeFilter.anyTime,
    this.maxDistance = DistanceRadiusFilter.anyDistance,
    this.status = StatusFilter.all,
    this.sortOrder = FeedSortOrder.recent,
  });

  final String keyword;
  final FeedTypeFilter type;
  final ItemCategory category;
  final String locationQuery;
  final DateRangeFilter dateRange;
  final DistanceRadiusFilter maxDistance;
  final StatusFilter status;
  final FeedSortOrder sortOrder;

  int get advancedFilterCount {
    var count = 0;
    if (locationQuery.trim().isNotEmpty) count++;
    if (dateRange != DateRangeFilter.anyTime) count++;
    if (maxDistance != DistanceRadiusFilter.anyDistance) count++;
    if (status != StatusFilter.all) count++;
    return count;
  }

  bool get hasAnyFilter =>
      keyword.trim().isNotEmpty ||
      type != FeedTypeFilter.all ||
      category != ItemCategory.all ||
      advancedFilterCount > 0;

  FeedFilter copyWith({
    String? keyword,
    FeedTypeFilter? type,
    ItemCategory? category,
    String? locationQuery,
    DateRangeFilter? dateRange,
    DistanceRadiusFilter? maxDistance,
    StatusFilter? status,
    FeedSortOrder? sortOrder,
  }) {
    return FeedFilter(
      keyword: keyword ?? this.keyword,
      type: type ?? this.type,
      category: category ?? this.category,
      locationQuery: locationQuery ?? this.locationQuery,
      dateRange: dateRange ?? this.dateRange,
      maxDistance: maxDistance ?? this.maxDistance,
      status: status ?? this.status,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  FeedFilter clearAll() {
    return FeedFilter(sortOrder: sortOrder);
  }

  bool matches(ItemReport item, {DateTime? referenceNow}) {
    final kw = keyword.trim().toLowerCase();
    if (kw.isNotEmpty) {
      final matchesKeyword = item.title.toLowerCase().contains(kw) ||
          item.description.toLowerCase().contains(kw) ||
          item.landmark.toLowerCase().contains(kw) ||
          item.neighbourhood.toLowerCase().contains(kw) ||
          item.category.label.toLowerCase().contains(kw) ||
          (item.additionalNotes?.toLowerCase().contains(kw) ?? false) ||
          (item.storageDetails?.toLowerCase().contains(kw) ?? false);
      if (!matchesKeyword) return false;
    }

    final matchesType = switch (type) {
      FeedTypeFilter.all => true,
      FeedTypeFilter.lost => item.type == ReportType.lost,
      FeedTypeFilter.found => item.type == ReportType.found,
    };
    if (!matchesType) return false;

    if (category != ItemCategory.all && item.category != category) {
      return false;
    }

    if (status.status != null && item.status != status.status) {
      return false;
    }

    final locQuery = locationQuery.trim().toLowerCase();
    if (locQuery.isNotEmpty) {
      final matchesLocation =
          item.neighbourhood.toLowerCase().contains(locQuery) ||
              item.landmark.toLowerCase().contains(locQuery) ||
              item.publicLocationLabel.toLowerCase().contains(locQuery);
      if (!matchesLocation) return false;
    }

    if (maxDistance.maxMeters != null) {
      if (item.distanceMetersFromUser > maxDistance.maxMeters!) {
        return false;
      }
    }

    if (dateRange != DateRangeFilter.anyTime) {
      if (!_matchesDateRange(item, dateRange, referenceNow ?? DateTime.now())) {
        return false;
      }
    }

    return true;
  }

  List<ItemReport> apply(List<ItemReport> items, {DateTime? referenceNow}) {
    final filtered = items
        .where((item) => matches(item, referenceNow: referenceNow))
        .toList();

    if (sortOrder == FeedSortOrder.nearest) {
      filtered.sort(
        (a, b) => a.distanceMetersFromUser.compareTo(b.distanceMetersFromUser),
      );
    }

    return filtered;
  }

  static bool _matchesDateRange(
    ItemReport item,
    DateRangeFilter range,
    DateTime now,
  ) {
    final parsedDate = _parseEventDate(item.eventDateLabel);
    final todayStart = DateTime(now.year, now.month, now.day);

    if (parsedDate != null) {
      final diffDays = todayStart.difference(parsedDate).inDays;
      return switch (range) {
        DateRangeFilter.anyTime => true,
        DateRangeFilter.today => diffDays == 0,
        DateRangeFilter.last7Days => diffDays >= 0 && diffDays <= 7,
      };
    }

    final relative = item.timeAgo.toLowerCase();
    final isTodayRelative = relative.contains('just now') ||
        relative.endsWith('m ago') ||
        relative.endsWith('h ago');
    final isRecentRelative = isTodayRelative || relative.contains('yesterday');

    return switch (range) {
      DateRangeFilter.anyTime => true,
      DateRangeFilter.today => isTodayRelative,
      DateRangeFilter.last7Days => isRecentRelative,
    };
  }

  static DateTime? _parseEventDate(String? label) {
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
