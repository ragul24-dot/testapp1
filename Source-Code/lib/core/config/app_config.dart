import 'package:flutter/foundation.dart';

/// Environment and deployment configuration loaded from `--dart-define`.
@immutable
class AppConfig {
  const AppConfig({
    this.environment = 'development',
    this.appName = 'Findora',
    this.apiBaseUrl = '',
    this.enableGoogleSignIn = true,
    this.defaultNeighbourhood = 'Maple Grove',
    this.maxPhotoUploadMb = 10,
  });

  factory AppConfig.fromEnvironment() {
    const env = String.fromEnvironment(
      'FINDORA_ENV',
      defaultValue: 'development',
    );
    const appName = String.fromEnvironment(
      'FINDORA_APP_NAME',
      defaultValue: 'Findora',
    );
    const apiBaseUrl = String.fromEnvironment(
      'FINDORA_API_BASE_URL',
      defaultValue: '',
    );
    const enableGoogle = bool.fromEnvironment(
      'FINDORA_ENABLE_GOOGLE_SIGN_IN',
      defaultValue: true,
    );
    const defaultNeighbourhood = String.fromEnvironment(
      'FINDORA_DEFAULT_NEIGHBOURHOOD',
      defaultValue: 'Maple Grove',
    );
    const maxPhotoMb = int.fromEnvironment(
      'FINDORA_MAX_PHOTO_MB',
      defaultValue: 10,
    );

    return const AppConfig(
      environment: env,
      appName: appName,
      apiBaseUrl: apiBaseUrl,
      enableGoogleSignIn: enableGoogle,
      defaultNeighbourhood: defaultNeighbourhood,
      maxPhotoUploadMb: maxPhotoMb,
    );
  }

  final String environment;
  final String appName;
  final String apiBaseUrl;
  final bool enableGoogleSignIn;
  final String defaultNeighbourhood;
  final int maxPhotoUploadMb;

  bool get isProduction => environment.toLowerCase() == 'production';
  bool get isStaging => environment.toLowerCase() == 'staging';
  bool get isDevelopment => !isProduction && !isStaging;
  bool get hasRemoteApi => apiBaseUrl.trim().isNotEmpty;
}
