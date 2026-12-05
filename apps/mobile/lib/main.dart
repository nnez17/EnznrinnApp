import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:enznrinn/app/app.dart';
import 'package:enznrinn/app/providers.dart';
import 'package:enznrinn/core/storage/preferences_store.dart';
import 'package:enznrinn/core/utils/formatters.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFormatters();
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
