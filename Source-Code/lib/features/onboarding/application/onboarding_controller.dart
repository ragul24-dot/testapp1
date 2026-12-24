import 'package:material_ui/material_ui.dart';

/// Tracks whether the user has completed or skipped the Findora onboarding tour.
class OnboardingController extends ChangeNotifier {
  OnboardingController({bool initialCompleted = false})
      : _hasCompleted = initialCompleted;

  bool _hasCompleted;

  bool get hasCompleted => _hasCompleted;

  void complete() {
    if (!_hasCompleted) {
      _hasCompleted = true;
      notifyListeners();
    }
  }

  void restart() {
    if (_hasCompleted) {
      _hasCompleted = false;
      notifyListeners();
    }
  }
}
