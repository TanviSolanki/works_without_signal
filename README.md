# Shop Visits

A Flutter app for logging shop visits when a field agent has no signal.

## Run

Install Flutter and start an Android emulator or connect a phone. From this folder run

```sh
flutter run
```

Flutter fetches dependencies on the first run. Select a device if prompted.

## Try the flow

1. Tap **Log visit**, enter a shop name, choose an outcome and add a note.
2. Save the visit. It appears under **Today** with a pending sync status.
3. Tap **Retry** or the sync icon to complete the fake sync. Pending visits are also retried every 15 seconds while the app is open and when it starts.
4. Close and reopen the app to see that visits remain on the device.

## How it works

The visit is saved as JSON in SharedPreferences before a sync attempt. The fake endpoint fails the first attempt and succeeds on the next one. Sync attempts and their status are saved locally. A queue serializes updates so a retry and a new visit cannot overwrite each other.

The Today screen filters visits using the phone's local date. Earlier visits remain stored. The fake endpoint is entirely local and does not send data to a server.

## Project structure

The app follows Model View ViewModel (MVVM).

- `lib/models/visit.dart` contains visit data and JSON conversion.
- `lib/views/` contains screens and the visit card.
- `lib/view_models/visit_view_model.dart` manages state, saving and retries.
- `lib/services/visit_service.dart` provides local storage and the fake sync endpoint.
- `lib/main.dart` creates the view model and starts the app.

## Checks

Run `flutter test` for all tests, or `flutter test test/visit_test.dart` for the visit tests.

The sync tests cover a failed request, a network exception, a successful retry, and skipping visits that are already synced. They also check retry after restart and JSON serialization.

Run `flutter analyze` for static analysis.

## Next step

For a production app I would move the visit history to SQLite and use an authenticated API with idempotency keys. I would also schedule background sync through the operating system.

## Coding agent

Codex helped me to implement the Flutter app, local storage, sync logic, and tests. I ran the app in Chrome, identified issues, and guided improvements to the UI, MVVM structure, and sync status label etc.