# GlowUp Supabase setup

1. Create a Supabase project and open **SQL Editor**.
2. Run `migrations/202612120001_local_first_sync.sql`.
3. In **Authentication → Providers**, enable Email. Choose whether sign-up requires email confirmation and configure email delivery for production.
4. In **Authentication → URL Configuration → Redirect URLs**, allow `io.supabase.glowup://login-callback/` for Android/iOS confirmation links.
5. Build with the project URL and publishable key from the Supabase Connect panel:

   ```powershell
   flutter run `
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
     --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
   ```

The publishable key is intended for client apps. Never put a service-role key in the Flutter app. With either define missing or invalid, GlowUp starts in guest/local mode. Database sync retries after connectivity returns; a missing migration leaves synced items queued on device.

Only the current plan settings, reminder preference, daily and weekly habit completion, and streak are synchronized. Photos, check-in notes, and observation entries are not written to Supabase.
