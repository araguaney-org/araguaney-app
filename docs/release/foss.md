# The `foss` variant

The repository promises that a `foss` build carries no proprietary code. Two
parts of the application cost something to keep that promise: push
notifications, which run on Firebase, and scanning, which on `main` runs on
Google ML Kit. This document says what each costs, how the variant is built,
and how the promise is checked rather than assumed.

## Why a flavor flag is not enough

`PushService` keeps Firebase out of every code path: `NoopPushService` is a
complete implementation, and nothing in the application can tell which one it
got. That is necessary and it is not sufficient.

A Dart dependency is not excluded by a `--dart-define`. The moment a package
is in `pubspec.yaml`, its native libraries are part of every artifact built
from that `pubspec.yaml`, whatever the flavor says at runtime. A build that
never calls Firebase still contains it, and anyone auditing the APK would find
it there.

So the variant is built from a checkout whose `pubspec.yaml` does not have
those dependencies.

## Building it

`tool/foss/apply.sh` turns a checkout of `main` into the `foss` variant. Run it
on a throwaway checkout, from the repository root:

```bash
tool/foss/apply.sh
flutter pub get
flutter build apk --release --dart-define=APP_FLAVOR=foss \
  --dart-define=API_BASE_URL=... --dart-define=WEB_BASE_URL=...
tool/foss/check_apk.sh build/app/outputs/flutter-apk/app-release.apk
```

The script makes two changes, and fails if either finds nothing to change:

1. **Notifications.** It removes `firebase_core` and `firebase_messaging`,
   deletes `lib/core/push/fcm_push_service.dart` (the only file that imports
   Firebase) and makes `push_providers.dart` return `NoopPushService`. Gradle
   needs no edit: the Google Services plugin is applied only when
   `android/app/google-services.json` exists.
2. **Scanning.** It replaces `mobile_scanner` with `flutter_zxing`, which
   decodes with zxing-cpp, and copies `tool/foss/scanner_engine.dart` over
   `lib/features/scanning/ui/scanner_engine.dart`. That file is the only one
   that knows which library decodes: the screens read `CameraRead` values and
   never see the library's types, so nothing else changes.

There is no `foss` branch to rebase. An earlier version of this document
described one; it never existed. A script applied to `main` cannot drift from
it the way a branch can.

## How it is checked

The `foss` workflow (`.github/workflows/foss.yml`) applies the script, checks
that no Firebase, `mobile_scanner` or ML Kit package is in the dependency tree,
analyses the result, builds a release APK and runs `tool/foss/check_apk.sh` on
it. That script fails if any dex file references `com.google.firebase`,
`com.google.mlkit` or `com.google.android.gms`. The workflow builds an APK, so
it runs only when a pull request touches something the variant depends on —
`pubspec.yaml`, `android/`, push, scanning or `tool/foss/` — or by hand.

**Keeping the two engines in step.** `tool/foss/scanner_engine.dart` is
excluded from analysis on `main`, where its package is not a dependency. A
change to the API of `lib/features/scanning/ui/scanner_engine.dart` has to be
made in both files; the workflow is what notices when it was not.

## What a `foss` build does and does not do

It does everything the application does, minus notifications. Login, offline
reading, online capture and the offline queue are identical code paths. What
is missing is that nobody tells the device when a risk review opens or a
shipment arrives; the same information is in the application, one refresh
away.

Scanning works with the other decoder. The Play build keeps ML Kit because it
reads damaged or angled barcodes better, which matters in a warehouse; the
`foss` build trades some of that for having no Google code.

## History: what the first check found (2026-11-28)

Before the scanner was swapped, the notification-only patch was built and the
APK inspected. It carried no Firebase Messaging, but `mobile_scanner` still
brought Google ML Kit, Google Play services (about 900 class references) and,
as ML Kit's own dependency, `firebase-components`. Removing push could not
remove them. That is why the scanner engine was put behind types of our own
and the variant swaps it.
