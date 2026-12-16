import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/platform/system_ui_config.dart';
import 'core/theme/app_typography.dart';
import 'features/history/data/history_database.dart';
import 'features/history/data/history_repository_impl.dart';
import 'features/history/presentation/providers/history_providers.dart';
import 'features/settings/data/settings_repository_impl.dart';
import 'features/settings/presentation/providers/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 100 % offline: prohíbe descargas HTTP de fuentes en tiempo de ejecución.
  AppTypography.configureOfflineFonts();

  // Edge-to-Edge obligatorio en Android.
  await SystemUiConfig.enableEdgeToEdge();

  // Pre-carga de preferencias locales para evitar parpadeo de tema al arrancar.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          SharedPreferencesSettingsRepository(prefs),
        ),
        historyRepositoryProvider.overrideWithValue(
          SqliteHistoryRepository(HistoryDatabase.instance),
        ),
      ],
      child: const CatculadorApp(),
    ),
  );
}
