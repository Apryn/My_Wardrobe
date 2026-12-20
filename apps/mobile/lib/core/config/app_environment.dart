enum AppEnvironment { development, staging, production }

class AppEnvironmentConfig {
  const AppEnvironmentConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.googleServerClientId,
    required this.googleIosClientId,
    this.enableInAppUpdater = true,
    this.githubReleasesRepo = 'Apryn/My_Wardrobe',
  });

  final AppEnvironment environment;
  final String apiBaseUrl;
  final String googleServerClientId;
  final String googleIosClientId;
  final bool enableInAppUpdater;
  final String githubReleasesRepo;

  bool get isDevelopment => environment == AppEnvironment.development;

  factory AppEnvironmentConfig.fromDefines() {
    const envName =
        String.fromEnvironment('APP_ENV', defaultValue: 'development');
    const apiBaseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:3000',
    );
    const serverClientId = String.fromEnvironment(
      'GOOGLE_SERVER_CLIENT_ID',
      defaultValue: '',
    );
    const iosClientId = String.fromEnvironment(
      'GOOGLE_IOS_CLIENT_ID',
      defaultValue: '',
    );
    const enableInAppUpdater = bool.fromEnvironment(
      'ENABLE_IN_APP_UPDATER',
      defaultValue: true,
    );
    const githubReleasesRepo = String.fromEnvironment(
      'GITHUB_RELEASES_REPO',
      defaultValue: 'Apryn/My_Wardrobe',
    );

    final environment = switch (envName.toLowerCase()) {
      'production' || 'prod' => AppEnvironment.production,
      'staging' => AppEnvironment.staging,
      _ => AppEnvironment.development,
    };

    return AppEnvironmentConfig(
      environment: environment,
      apiBaseUrl: apiBaseUrl,
      googleServerClientId: serverClientId,
      googleIosClientId: iosClientId,
      enableInAppUpdater: enableInAppUpdater,
      githubReleasesRepo: githubReleasesRepo,
    );
  }
}
