// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app_language.dart';
import 'app/main_shell.dart';
import 'core/storage/local_store.dart';
import 'core/supabase/supabase_config.dart';
import 'core/supabase/supabase_sync_service.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  final store = LocalStore();
  final languageController = LanguageController(
    store: store,
    initial: await store.loadLanguage(),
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
      theme: buildAppTheme(),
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
      builder: (context, child) =>
          Localizations.localeOf(context).languageCode == 'ar'
          ? Theme(data: withoutLetterSpacing(Theme.of(context)), child: child!)
          : child!,
      home: MainShell(
        syncService: syncService,
        languageController: languageController,
      ),
    ),
  );
}
