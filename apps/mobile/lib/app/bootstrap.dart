import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../core/config/app_environment.dart';
import '../core/di/providers.dart';
import '../core/logging/app_logger.dart';
import 'app.dart';
import 'router/app_router.dart';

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

  // Pre-check onboarding completion so first-time users see onboarding cleanly.
  String initialRoute = AppRoutes.home;
  final probeContainer = ProviderContainer(
    overrides: [
      appEnvironmentProvider.overrideWithValue(env),
      ...overrides,
    ],
  );
  try {
    final prefs =
        await probeContainer.read(accountRepositoryProvider).getPreferences();
    initialRoute =
        prefs.onboardingCompleted ? AppRoutes.home : AppRoutes.onboarding;
  } catch (err, st) {
    AppLogger.warning(
      'Could not pre-read onboarding preference; defaulting to Home',
      err,
      st,
    );
  } finally {
    probeContainer.dispose();
  }

  final container = ProviderContainer(
    overrides: [
      appEnvironmentProvider.overrideWithValue(env),
      initialRouteProvider.overrideWithValue(initialRoute),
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
