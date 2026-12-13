import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../core/config/app_environment.dart';
import '../core/di/providers.dart';
import '../core/logging/app_logger.dart';
import 'app.dart';

Future<void> bootstrap({
  List<Override> overrides = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final env = AppEnvironmentConfig.fromDefines();
  AppLogger.initialize(
    level: env.isDevelopment ? Level.ALL : Level.INFO,
  );

  FlutterError.onError = (details) {
    AppLogger.error(
      'Uncaught Flutter framework error',
      details.exception,
      details.stack,
    );
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught platform dispatcher error', error, stack);
    return true;
  };

  final container = ProviderContainer(
    overrides: [
      appEnvironmentProvider.overrideWithValue(env),
      ...overrides,
    ],
  );

  // Restore any persisted secure session at startup.
  unawaited(container.read(authControllerProvider.notifier).restoreSession());

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const MyWardrobeApp(),
    ),
  );
}
