import 'package:material_ui/material_ui.dart';

/// Supported authentication providers in Findora.
enum AuthProviderType { email, google }

/// Authenticated Findora neighbour profile.
@immutable
class AuthUser {
  const AuthUser({
    required this.id,
    required this.displayName,
    required this.email,
    required this.neighbourhood,
    required this.provider,
  });

  final String id;
  final String displayName;
  final String email;
  final String neighbourhood;
  final AuthProviderType provider;
}

/// Domain exception carrying a clear, user-facing authentication message.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
