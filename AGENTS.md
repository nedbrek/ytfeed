# AGENTS.md

## Overview
`ytfeed` is a Flutter (Android) app that fetches YouTube channel RSS feeds concurrently, filters out Shorts, and displays videos newest-first.

## Environment & Conventions
- **Flutter SDK:** `/usr/local/ned/dev/gnu/flutter/bin/flutter` (Flutter 3.50.3 / Dart 3.14.3). Prefer this binary over `dart` on `PATH`.
- **UI package:** Use `import 'package:material_ui/material_ui.dart';` instead of `package:flutter/material.dart` (deprecated after Flutter v3.47.0-0.0.pre).
- **Feed URLs:** Always build RSS URLs with `Uri.https('www.youtube.com', '/feeds/videos.xml', {'channel_id': channelId})` so `channel_id` is encoded and the `youtube.com` -> `www.youtube.com` redirect is avoided.
- **Testing:** Keep XML parsing in `YouTubeRssService.parseFeedXml` and inject `feedLoader` into `YtFeedApp` so tests don't make real network calls.
- **Git:** This is an app, so keep `pubspec.lock` tracked. Keep generated/local paths (`.dart_tool/`, `.idea/caches/`, `.idea/libraries/`, `/build/`) in `.gitignore`.

## Project Structure
- `lib/main.dart` — Material 3 app (`YtFeedApp`, `FeedPage`) with light/dark themes, pull-to-refresh, refresh action button, and tap-to-copy video URL. Default channels live in `_defaultChannelIds`.
- `lib/youtube_rss_service.dart` — `VideoItem` model and `YouTubeRssService` (concurrent feed fetch, Shorts filtering, newest-first sort, `parseFeedXml`, `debugPrint` error logging).
- `test/widget_test.dart` — Unit test for `parseFeedXml` (including Shorts filtering) and widget smoke test for `YtFeedApp`.
- `pubspec.yaml` — Dependencies: `flutter`, `material_ui`, `http`, `xml`; dev dependencies: `flutter_test`, `flutter_lints`.
- `android/app/src/main/AndroidManifest.xml` — Declares `android.permission.INTERNET` for release builds.

## Commands
```bash
/usr/local/ned/dev/gnu/flutter/bin/flutter pub get
/usr/local/ned/dev/gnu/flutter/bin/flutter analyze
/usr/local/ned/dev/gnu/flutter/bin/flutter test
/usr/local/ned/dev/gnu/flutter/bin/flutter run
```
