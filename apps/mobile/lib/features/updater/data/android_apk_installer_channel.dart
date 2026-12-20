import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/app_update_models.dart';

enum ApkInstallResult {
  started,
  needsPermission,
  unsupportedPlatform,
}

abstract class AppUpdaterPlatformGateway {
  Future<InstalledAppVersion> getInstalledVersion();
  Future<bool> canRequestPackageInstalls();
  Future<void> openUnknownAppSourcesSettings();
  Future<ApkInstallResult> installApk(String filePath);
  Future<Directory> getUpdatesCacheDirectory();
}

class MethodChannelAppUpdaterGateway implements AppUpdaterPlatformGateway {
  MethodChannelAppUpdaterGateway({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(_channelName);

  static const _channelName = 'com.mywardrobe.app/app_updater';
  final MethodChannel _channel;

  @override
  Future<InstalledAppVersion> getInstalledVersion() async {
    if (!Platform.isAndroid) {
      return const InstalledAppVersion(versionName: '0.1.0', versionCode: 1);
    }
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getInstalledVersion',
      );
      final name = (raw?['versionName'] as String?) ?? '0.1.0';
      final code = (raw?['versionCode'] as int?) ?? 1;
      return InstalledAppVersion(versionName: name, versionCode: code);
    } on MissingPluginException {
      return const InstalledAppVersion(versionName: '0.1.0', versionCode: 1);
    }
  }

  @override
  Future<bool> canRequestPackageInstalls() async {
    if (!Platform.isAndroid) return false;
    try {
      final allowed = await _channel.invokeMethod<bool>(
        'canRequestPackageInstalls',
      );
      return allowed ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> openUnknownAppSourcesSettings() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('openUnknownAppSourcesSettings');
    } on MissingPluginException {
      // Ignore in widget tests / non-Android hosts
    }
  }

  @override
  Future<ApkInstallResult> installApk(String filePath) async {
    if (!Platform.isAndroid) return ApkInstallResult.unsupportedPlatform;
    final status = await _channel.invokeMethod<String>(
      'installApk',
      {'filePath': filePath},
    );
    if (status == 'needs_permission') {
      return ApkInstallResult.needsPermission;
    }
    return ApkInstallResult.started;
  }

  @override
  Future<Directory> getUpdatesCacheDirectory() async {
    final temp = await getTemporaryDirectory();
    final dir = Directory(p.join(temp.path, 'updates'));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
