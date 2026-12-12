import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app_language.dart';
import 'app/main_shell.dart';
import 'core/feedback/sound_service.dart';
import 'core/storage/local_store.dart';
import 'core/supabase/supabase_config.dart';
import 'core/supabase/supabase_sync_service.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'shared/utils/date_labels.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  useWesternDigits();
  await SupabaseConfig.initialize();
  final store = LocalStore();
  final languageController = LanguageController(
    store: store,
    initial: await store.loadLanguage(),
  );
  unawaited(
    SoundService.instance.init(enabled: await store.loadSoundsEnabled()),
  );
  final syncService = SupabaseConfig.initialized
      ? SupabaseSyncService(
          store: LocalStore(),
          client: Supabase.instance.client,
        )
      : null;
  syncService?.start();
  runApp(
    GlowUpApp(syncService: syncService, languageController: languageController),
  );
}

final _latinTheme = buildAppTheme();
final _arabicTheme = buildAppTheme(arabic: true);

class GlowUpApp extends StatelessWidget {
  final SupabaseSyncService? syncService;
  final LanguageController languageController;
  const GlowUpApp({
    super.key,
    this.syncService,
    required this.languageController,
  });
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: languageController,
    builder: (context, _, _) => MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: _latinTheme,
      locale: languageController.locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeListResolutionCallback: (locales, _) =>
          resolveDeviceLocale(locales),
      builder: (context, child) => Theme(
        data: Localizations.localeOf(context).languageCode == 'ar'
            ? _arabicTheme
            : _latinTheme,
        child: child!,
      ),
      home: MainShell(
        syncService: syncService,
        languageController: languageController,
      ),
    ),
  );
}
