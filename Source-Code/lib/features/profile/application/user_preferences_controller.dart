import 'package:material_ui/material_ui.dart';

import '../../items/domain/item_model.dart';
import '../../location/domain/neighbourhood_location.dart';

/// Stores user contact, location, privacy, and account notification settings.
class UserPreferencesController extends ChangeNotifier {
  ContactPreference _defaultContactPreference = ContactPreference.inAppChat;
  bool _hidePrivateContactDetails = true;
  bool _allowNeighbourMessages = true;

  String _neighbourhood = 'Maple Grove';
  double _alertRadiusKm = 1.0;
  LocationPrivacyMode _defaultPrivacyMode = LocationPrivacyMode.approximateZone;

  bool _matchAlertsEnabled = true;
  bool _emailDigestEnabled = false;

  ContactPreference get defaultContactPreference => _defaultContactPreference;
  bool get hidePrivateContactDetails => _hidePrivateContactDetails;
  bool get allowNeighbourMessages => _allowNeighbourMessages;

  String get neighbourhood => _neighbourhood;
  double get alertRadiusKm => _alertRadiusKm;
  LocationPrivacyMode get defaultPrivacyMode => _defaultPrivacyMode;

  bool get matchAlertsEnabled => _matchAlertsEnabled;
  bool get emailDigestEnabled => _emailDigestEnabled;

  void setDefaultContactPreference(ContactPreference preference) {
    if (_defaultContactPreference == preference) return;
    _defaultContactPreference = preference;
    notifyListeners();
  }

  void setHidePrivateContactDetails(bool hide) {
    if (_hidePrivateContactDetails == hide) return;
    _hidePrivateContactDetails = hide;
    notifyListeners();
  }

  void setAllowNeighbourMessages(bool allow) {
    if (_allowNeighbourMessages == allow) return;
    _allowNeighbourMessages = allow;
    notifyListeners();
  }

  void setNeighbourhood(String neighbourhood) {
    final trimmed = neighbourhood.trim();
    if (trimmed.isEmpty || _neighbourhood == trimmed) return;
    _neighbourhood = trimmed;
    notifyListeners();
  }

  void setAlertRadiusKm(double radiusKm) {
    if (_alertRadiusKm == radiusKm) return;
    _alertRadiusKm = radiusKm;
    notifyListeners();
  }

  void setDefaultPrivacyMode(LocationPrivacyMode mode) {
    if (_defaultPrivacyMode == mode) return;
    _defaultPrivacyMode = mode;
    notifyListeners();
  }

  void setMatchAlertsEnabled(bool enabled) {
    if (_matchAlertsEnabled == enabled) return;
    _matchAlertsEnabled = enabled;
    notifyListeners();
  }

  void setEmailDigestEnabled(bool enabled) {
    if (_emailDigestEnabled == enabled) return;
    _emailDigestEnabled = enabled;
    notifyListeners();
  }
}
