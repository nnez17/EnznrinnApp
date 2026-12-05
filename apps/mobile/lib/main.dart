import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:enznrinn/app/app.dart';
import 'package:enznrinn/app/providers.dart';
import 'package:enznrinn/core/storage/preferences_store.dart';
import 'package:enznrinn/core/utils/formatters.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFormatters();
  // Load the glass shaders and GPU pipeline before the first frame. Skipped on
  // web (no Impeller): there the renderer uses FakeGlass, and awaiting would
  // only delay startup.
  if (!kIsWeb) {
    await LiquidGlass.precache().catchError((_) {});
  }
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        preferencesStoreProvider.overrideWithValue(PreferencesStore(prefs)),
      ],
      child: const EnznrinnApp(),
    ),
  );
}
