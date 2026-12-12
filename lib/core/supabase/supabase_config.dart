import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class SupabaseConfig {
  static const projectUrl = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool initialized = false;
  static String? initializationError;

  static bool get configured =>
      projectUrl.startsWith('https://') && publishableKey.isNotEmpty;

  static Future<void> initialize() async {
    if (!configured) {
      debugPrint(
        'GlowUp is running locally. Supabase is not configured; provide '
        'SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY with --dart-define to enable accounts.',
      );
      return;
    }

    try {
      await Supabase.initialize(
        url: projectUrl,
        publishableKey: publishableKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      initialized = true;
    } catch (error, stackTrace) {
      initializationError = error.toString();
      debugPrint('Supabase initialization failed; continuing locally: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
