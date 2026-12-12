# GlowUp | جلو أب

A local-first self-care and grooming coach: small daily habits, guided check-ins and private progress, in Arabic and English.

| Today | Today (Arabic) | Check-in (Arabic) | Library | Progress |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/today.png" width="200" alt="Today screen"> | <img src="docs/screenshots/today-ar.png" width="200" alt="Today screen in Arabic"> | <img src="docs/screenshots/check-in-ar.png" width="200" alt="Check-in screen in Arabic"> | <img src="docs/screenshots/library.png" width="200" alt="Library screen"> | <img src="docs/screenshots/progress.png" width="200" alt="Progress screen"> |

## Download

Get the latest Android APK from **[Releases](https://github.com/itsjix1/glowup/releases/latest)**.

## Features

- **Today plan**: a short list of daily and weekly habits, a personal goal and plan length, with a streak and a once-a-day celebration when everything is done.
- **Guided check-ins**: an optional photo from the camera or gallery, notes, and practical observations with next steps.
- **Library**: short guides on posture and mobility, skin care, grooming, hair, glasses, colours and personal style.
- **Progress**: weekly consistency chart, streak and a private journal of past check-ins.
- **Arabic and English**: full localisation with right-to-left layout, Arabic typography, Western digits, and notes shown in their own text direction.
- **Works without an account**: guest mode is fully featured; an optional email account syncs your plan across devices.
- **Feel**: subtle motion (respects reduced-motion), short interface sounds that follow silent mode and can be turned off.

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter, Dart 3 |
| Local storage | `shared_preferences`, `path_provider` (photos in app storage) |
| Accounts and sync | Supabase (`supabase_flutter`): email auth with PKCE, Postgres with row-level security |
| Connectivity | `connectivity_plus` |
| Localisation | `flutter_localizations`, `intl`, ARB files (`en`, `ar`) |
| Motion and sound | `flutter_animate`, `audioplayers` |
| Media | `image_picker` |
| Fonts | Plus Jakarta Sans, IBM Plex Sans Arabic (SIL OFL) |
| Tooling | `flutter_lints`, `flutter_launcher_icons`, `flutter_native_splash` |

## Privacy by design

Photos, notes and check-ins stay on the device. They are saved in the app's local storage and are never uploaded.

Only the plan (goal, plan length, reminder preference, streak) and habit completions sync, and only after you sign in. Each Supabase table has row-level security so a user can read and write only their own rows. The app ships with the publishable key only; no service-role key is ever used on the client.

## Local-first sync

Every change is written to the device first, so the app never waits on the network.

1. A local write (checking a habit, changing the plan) also bumps a **sync revision** counter and sets a **pending** flag.
2. If you are signed in, a sync is requested in the background. It runs when the device comes back online, every two minutes as a fallback, and right after sign-in.
3. A sync pulls the remote plan and habit logs, merges them with the local ones by `updated_at` (newest wins; on an exact tie a completed habit is kept), recomputes the streak and upserts the result.
4. If the revision changed while the sync was running, the pending flag stays set and another pass runs. On any error the flag also stays set, so the change waits in the queue until the next retry.
5. The device remembers which account it last synced with. Signing in with a different account shows a conflict instead of mixing two people's data.

Without Supabase configured, or without signing in, the app simply runs in local mode.

## Not medical advice

GlowUp offers general self-care and grooming suggestions. It is not medical or dermatological advice. See a qualified professional for any health or skin concern.

## Project structure

```
lib/
  app/            App shell and bottom navigation
  core/
    feedback/     Interface sounds
    storage/      Local store, sync queue markers, plan goals
    supabase/     Supabase setup and sync service
    theme/        Colours, typography and spacing
  data/           Habits and check-in observation content
  features/       today, check_in, library, progress, profile
  l10n/           ARB files and generated localisations
  shared/         Motion helpers, utilities and reusable widgets
supabase/
  migrations/     Tables and row-level security policies
test/             Unit, localisation and widget layout tests
docs/screenshots/ README images
```

## Run locally

Requires a Flutter SDK with Dart 3.9 or newer (developed on Flutter 3.50, stable).

```bash
flutter pub get
flutter run
```

That runs GlowUp in local mode. To enable accounts and sync, set up a Supabase project as described in [`supabase/README.md`](supabase/README.md), then pass its URL and publishable key:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

The same `--dart-define` flags work with `flutter build apk --release`.

## Tests

```bash
flutter analyze
flutter test
```

The tests cover habit and observation content, plan goals, Arabic digits, the daily celebration rule, matching ARB keys in both languages, and page layouts in English and Arabic at small screen sizes and large text scales.

## License

[MIT](LICENSE) © 2026 Taha Ammar
