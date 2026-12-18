import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'app/museum_app.dart';
import 'providers/core_providers.dart';
import 'services/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Clean, permanent URLs such as /artifacts/ART-0001 (no '#'); these are
  // what the QR codes will encode. Hosting must rewrite all paths to
  // index.html (configured in Phase 8).
  usePathUrlStrategy();

  // Load saved settings before the first frame so the saved language and
  // theme are applied immediately.
  final PreferencesService preferences = await PreferencesService.create();

  // Firebase is NOT started here: the visitor-facing (offline-first, seed
  // asset backed) experience never needs it, and admin screens are the
  // only ones that do. It starts on demand (see `firebaseInitProvider`)
  // when an admin screen first needs it, so visitors never download the
  // Firebase SDK and the splash screen paints without waiting for it.
  runApp(
    ProviderScope(
      overrides: [preferencesServiceProvider.overrideWithValue(preferences)],
      child: const MuseumApp(),
    ),
  );
}
