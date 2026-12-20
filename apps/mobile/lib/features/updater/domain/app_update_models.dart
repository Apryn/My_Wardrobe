class InstalledAppVersion {
  const InstalledAppVersion({
    required this.versionName,
    required this.versionCode,
  });

  final String versionName;
  final int versionCode;

  String get displayLabel => 'v$versionName (build $versionCode)';
}

class AppReleaseInfo {
  const AppReleaseInfo({
    required this.tagName,
    required this.versionName,
    required this.versionCode,
    required this.releaseNotes,
    required this.apkDownloadUrl,
    required this.apkFileName,
    required this.apkSizeBytes,
    this.expectedSha256,
    this.publishedAt,
  });

  final String tagName;
  final String versionName;
  final int? versionCode;
  final String releaseNotes;
  final String apkDownloadUrl;
  final String apkFileName;
  final int apkSizeBytes;
  final String? expectedSha256;
  final DateTime? publishedAt;

  String get displayLabel => versionCode != null
      ? 'v$versionName (build $versionCode)'
      : 'v$versionName';
}

enum AppUpdatePhase {
  idle,
  checking,
  upToDate,
  available,
  downloading,
  verifying,
  readyToInstall,
  needsInstallPermission,
  error,
}

class AppUpdateState {
  const AppUpdateState({
    this.phase = AppUpdatePhase.idle,
    this.installedVersion = const InstalledAppVersion(
      versionName: '0.1.0',
      versionCode: 1,
    ),
    this.availableRelease,
    this.downloadProgress = 0.0,
    this.downloadedApkPath,
    this.statusMessage,
    this.errorMessage,
    this.bannerDismissed = false,
  });

  final AppUpdatePhase phase;
  final InstalledAppVersion installedVersion;
  final AppReleaseInfo? availableRelease;
  final double downloadProgress;
  final String? downloadedApkPath;
  final String? statusMessage;
  final String? errorMessage;
  final bool bannerDismissed;

  AppUpdateState copyWith({
    AppUpdatePhase? phase,
    InstalledAppVersion? installedVersion,
    AppReleaseInfo? Function()? availableRelease,
    double? downloadProgress,
    String? Function()? downloadedApkPath,
    String? Function()? statusMessage,
    String? Function()? errorMessage,
    bool? bannerDismissed,
  }) {
    return AppUpdateState(
      phase: phase ?? this.phase,
      installedVersion: installedVersion ?? this.installedVersion,
      availableRelease:
          availableRelease != null ? availableRelease() : this.availableRelease,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      downloadedApkPath: downloadedApkPath != null
          ? downloadedApkPath()
          : this.downloadedApkPath,
      statusMessage:
          statusMessage != null ? statusMessage() : this.statusMessage,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      bannerDismissed: bannerDismissed ?? this.bannerDismissed,
    );
  }
}

class ParsedVersion {
  const ParsedVersion({
    required this.major,
    required this.minor,
    required this.patch,
    this.buildNumber,
  });

  final int major;
  final int minor;
  final int patch;
  final int? buildNumber;

  String get normalizedName => '$major.$minor.$patch';
}

ParsedVersion? parseAppVersionString(String raw) {
  final cleaned = raw.trim().replaceFirst(RegExp(r'^[vV]'), '');
  final match = RegExp(
    r'^(\d+)\.(\d+)\.(\d+)(?:[+-](?:build\.)?(\d+))?',
  ).firstMatch(cleaned);
  if (match == null) return null;

  return ParsedVersion(
    major: int.parse(match.group(1)!),
    minor: int.parse(match.group(2)!),
    patch: int.parse(match.group(3)!),
    buildNumber: match.group(4) != null ? int.parse(match.group(4)!) : null,
  );
}

bool isReleaseNewerThanInstalled(
  InstalledAppVersion installed,
  AppReleaseInfo release,
) {
  final current = parseAppVersionString(installed.versionName);
  final candidate = parseAppVersionString(release.versionName);
  if (current == null || candidate == null) {
    if (release.versionCode != null) {
      return release.versionCode! > installed.versionCode;
    }
    return false;
  }

  if (candidate.major != current.major) return candidate.major > current.major;
  if (candidate.minor != current.minor) return candidate.minor > current.minor;
  if (candidate.patch != current.patch) return candidate.patch > current.patch;

  if (release.versionCode != null) {
    return release.versionCode! > installed.versionCode;
  }
  return false;
}
