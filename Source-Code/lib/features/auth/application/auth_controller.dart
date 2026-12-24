import 'package:material_ui/material_ui.dart';

import '../domain/auth_user.dart';

class _StoredAccount {
  const _StoredAccount({
    required this.user,
    required this.password,
  });

  final AuthUser user;
  final String password;
}

/// Coordinates local/offline-first email and optional Google authentication state.
class AuthController extends ChangeNotifier {
  AuthController({AuthUser? initialUser, bool startAsGuest = false})
      : _currentUser = initialUser,
        _isGuest = startAsGuest {
    _accounts['neighbour@findora.app'] = const _StoredAccount(
      user: AuthUser(
        id: 'user-demo-1',
        displayName: 'Ragul N.',
        email: 'neighbour@findora.app',
        neighbourhood: 'Maple Grove',
        provider: AuthProviderType.email,
      ),
      password: 'Findora123',
    );
  }

  final Map<String, _StoredAccount> _accounts = {};

  AuthUser? _currentUser;
  bool _isGuest;
  bool _isLoading = false;
  String? _errorMessage;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isGuest => _isGuest;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void continueAsGuest() {
    _currentUser = null;
    _isGuest = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _beginRequest();
    final normalizedEmail = email.trim().toLowerCase();
    final account = _accounts[normalizedEmail];

    if (account == null || account.password != password) {
      _fail(
        'Incorrect email or password. Double-check your details and try again.',
      );
      return false;
    }

    _currentUser = account.user;
    _isGuest = false;
    _finishRequest();
    return true;
  }

  Future<bool> signUpWithEmail({
    required String fullName,
    required String email,
    required String neighbourhood,
    required String password,
  }) async {
    _beginRequest();
    final normalizedEmail = email.trim().toLowerCase();

    if (_accounts.containsKey(normalizedEmail)) {
      _fail(
        'An account with $normalizedEmail already exists. Try signing in instead.',
      );
      return false;
    }

    final user = AuthUser(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      displayName: fullName.trim(),
      email: normalizedEmail,
      neighbourhood: neighbourhood.trim(),
      provider: AuthProviderType.email,
    );

    _accounts[normalizedEmail] = _StoredAccount(
      user: user,
      password: password,
    );
    _currentUser = user;
    _isGuest = false;
    _finishRequest();
    return true;
  }

  Future<bool> signInWithGoogle() async {
    _beginRequest();
    const googleEmail = 'alex.maple@gmail.com';
    final existing = _accounts[googleEmail];
    final user = existing?.user ??
        const AuthUser(
          id: 'user-google-1',
          displayName: 'Alex Rivera',
          email: googleEmail,
          neighbourhood: 'Maple Grove',
          provider: AuthProviderType.google,
        );

    _accounts.putIfAbsent(
      googleEmail,
      () => _StoredAccount(user: user, password: ''),
    );
    _currentUser = user;
    _isGuest = false;
    _finishRequest();
    return true;
  }

  Future<bool> sendPasswordReset({required String email}) async {
    _beginRequest();
    final normalizedEmail = email.trim().toLowerCase();
    final account = _accounts[normalizedEmail];

    if (account == null) {
      _fail(
        'No Findora account was found for $normalizedEmail. Check the spelling or create a new account.',
      );
      return false;
    }

    if (account.user.provider == AuthProviderType.google) {
      _fail(
        'This account uses Google Sign-In. Please continue with Google instead of resetting a password.',
      );
      return false;
    }

    _finishRequest();
    return true;
  }

  void signOut() {
    _currentUser = null;
    _isGuest = false;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  void _beginRequest() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _finishRequest() {
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  void _fail(String message) {
    _isLoading = false;
    _errorMessage = message;
    notifyListeners();
  }
}
