import 'package:material_ui/material_ui.dart';

/// Reasons neighbours can flag a suspicious or unsafe report.
enum SuspiciousReportReason {
  spamOrMisleading('Spam or misleading post'),
  ransomOrFee('Requests money or reward upfront'),
  privateInfoExposed('Exposes private phone, ID, or address'),
  duplicateOrFake('Duplicate or fabricated report');

  const SuspiciousReportReason(this.label);

  final String label;
}

/// Tracks community trust indicators, confirmed item returns, and moderation flags.
class TrustController extends ChangeNotifier {
  int _trustScore = 96;
  int _verifiedReturns = 3;
  int _helpfulPosts = 5;
  final Map<String, SuspiciousReportReason> _flaggedPosts = {};
  final Set<String> _confirmedItemIds = {'item-104'};

  int get trustScore => _trustScore;
  int get verifiedReturns => _verifiedReturns;
  int get helpfulPosts => _helpfulPosts;
  int get flaggedCount => _flaggedPosts.length;

  List<String> get badges => [
        'Verified Neighbour',
        if (_verifiedReturns >= 3) 'Trusted Returner',
        '1 km Local Circle',
        if (_trustScore >= 95) 'High Community Trust',
      ];

  bool isReturnConfirmed(String itemId) => _confirmedItemIds.contains(itemId);
  bool isFlagged(String itemId) => _flaggedPosts.containsKey(itemId);
  SuspiciousReportReason? flagReasonFor(String itemId) => _flaggedPosts[itemId];

  void recordReturnConfirmation(String itemId) {
    if (_confirmedItemIds.add(itemId)) {
      _verifiedReturns++;
      _trustScore = (_trustScore + 1).clamp(0, 100);
      notifyListeners();
    }
  }

  void recordSuspiciousFlag(String itemId, SuspiciousReportReason reason) {
    _flaggedPosts[itemId] = reason;
    notifyListeners();
  }

  void incrementHelpfulPosts() {
    _helpfulPosts++;
    notifyListeners();
  }
}
