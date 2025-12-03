# app1 (Knovator)

A Flutter project used for demonstrating a posts list UI with local caching and background synchronization.

## Project Info

- Flutter: 3.32.5 (as used in this project)
- Dart: 3.8.1

## **Architecture**

- **Pattern & Organization**: The app follows a simple Model-View-Controller style using GetX for state management and dependency injection.
	- `lib/models/` contains data models (e.g. `ProfileListModel`).
	- `lib/screens/.../view/` contains UI widgets (views).
	- `lib/screens/.../controller/` contains GetX controllers that fetch data, manage timers, and coordinate UI state.
- **Data flow**: Controllers are responsible for loading data (from local cache and remote API), exposing reactive lists (`RxList`) to the views, and persisting changes back to local storage.
- **Caching & Sync**: On startup the controller attempts to load posts from local storage (SharedPreferences) and displays them immediately. A background API call then fetches fresh data and replaces the list if different, persisting the updated list back to storage. Timers and read-state are serialized so the UI can resume where it left off.
- **Timers & Visibility**: `visibility_detector` is used in the list view to pause/resume item timers when an item scrolls out of view (or when a detail screen is opened).

## **Third-party libraries**

The project relies on a few packages (versions from `pubspec.yaml` at time of editing):

- `get` — GetX for state management, dependency injection, and navigation. (e.g. `^4.7.3`)
- `http` — Simple HTTP client for API requests. (e.g. `^1.6.0`)
- `visibility_detector` — Detect widget visibility to pause/resume timers. (e.g. `^0.4.0+2`)
- `shared_preferences` — Local key/value storage used for caching posts. (e.g. `^2.1.1`)

These packages are lightweight and well-suited for small-to-medium Flutter apps focused on responsive UI and simple caching.

## **Caching behavior (what changed / why)**

- Cached posts are stored under the `cached_posts` key in `SharedPreferences` as a JSON array.
- When the app starts, cached posts (if present) are shown immediately so the UI is responsive.
- The app then performs a background fetch from the remote API. If the fresh list differs (IDs/titles/body), the controller replaces the list and updates the cache.
- Marking an item as "read" updates the model and persists the change immediately.

This design gives users instant feedback while ensuring eventual consistency with the server.

## **How to run (Windows PowerShell)**

Prerequisites:

- Install Flutter (compatible with the project's Flutter/Dart versions).
- Ensure an emulator or device is available.

Commands (run in project root `d:\Darshan\ravi\Knovator\Knovator`):

```powershell
flutter pub get
# Run on the selected emulator or connected device
flutter run
```

Tips:

- To run in debug mode from VS Code: open the project and press `F5` or use the Run panel.
- To run on a specific device: use `flutter devices` to list devices, then `flutter run -d <deviceId>`.

## **Clear cache (debugging)**

If you want to clear stored posts during development, you can remove the key from `SharedPreferences` programmatically:

```dart
final prefs = await SharedPreferences.getInstance();
await prefs.remove('cached_posts');
```

Or simply uninstall the app from the device/emulator and reinstall.

## **Troubleshooting**

- If you see dependency issues, run `flutter pub get` again.
- If the app crashes on startup, check the debug console in your IDE or run `flutter run -v` for verbose logs.
- For platform-specific setup (Android/iOS), ensure platform tooling (Android SDK, Xcode) is correctly installed.

## **Notes & Next Steps**

- The cache merging strategy is conservative and replaces the list if content differs. If you need to preserve user-modified state (e.g., read flags, remaining timer) when merging, we can implement a merge-by-ID strategy that preserves local fields and applies server updates selectively.
- If you'd like, I can add a small developer screen to inspect/clear cache, or add unit/widget tests for the controller logic.

---

If you'd like I can run `flutter pub get` and start the app, or add the optional merge-preservation behavior next.
