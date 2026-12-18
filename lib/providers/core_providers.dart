import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/app_environment.dart';
import '../repositories/settings_repository.dart';
import '../services/preferences_service.dart';

/// The initialised [PreferencesService]. Must be overridden in `main()`
/// (and in tests) with an instance created by [PreferencesService.create].
final preferencesServiceProvider = Provider<PreferencesService>(
  (ref) => throw UnimplementedError('preferencesServiceProvider must be overridden at startup.'),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(preferencesServiceProvider)),
);

/// Current runtime environment (local preview until Firebase is configured).
final appEnvironmentProvider = Provider<AppEnvironment>((ref) => AppEnvironment.current);
