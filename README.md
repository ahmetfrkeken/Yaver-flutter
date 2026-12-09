# Yaver Flutter

Flutter client for **Yaver**, an AI-assisted task manager. Built with Flutter, Riverpod and Material 3.
The backend lives in a separate repo: [`yaver-backend`](https://github.com/ahmetfrkeken/Yaver-backend).

## Features
- Login / register with JWT, token kept in secure storage
- Session restore on launch; short-lived access token renewed silently with a refresh token, logout when the session expires
- Task list: complete, swipe to delete (optimistic updates), sorted by due date and priority
- Task form: title, note, due date, priority, category and tags (with suggestions)
- Filter the list by category or tag; overdue tasks are highlighted
- Category management (name + colour) from the profile screen
- Due-date reminders as local notifications: one daily summary the evening before and on the due date, times set in the profile
- AI assistant chat: add, update, complete or list tasks in plain language; deletions need a tap on a confirmation card; chats are kept on the server
- Turkish and English (gen-l10n), light and dark theme

## Tech stack
- Flutter, Material 3
- Riverpod 3 + riverpod_generator (state as `DataState<T>`)
- get_it + injectable (dependency injection)
- Dio + Retrofit + json_serializable (networking, errors mapped by `safeApiCall`)
- go_router (navigation)
- flutter_secure_storage, shared_preferences
- flutter_local_notifications + timezone (reminders)

## Project structure
```
lib/
├── core/        # config, di, network, session, storage, routing, theme, shared widgets
├── features/
│   ├── auth/    # data/ (repository, models) + presentation/ (screen, providers)
│   ├── splash/
│   ├── tasks/
│   ├── categories/
│   ├── assistant/  # conversation list, chat screen, delete proposal card
│   └── profile/
└── l10n/        # app_tr.arb (template), app_en.arb
```

## Planned
- [x] Richer tasks: due date, priority, note, categories, tags
- [x] AI assistant chat (natural language to task actions)
- [ ] Streamed assistant responses
- [ ] Account deletion, password change

## Run locally
1. Start the backend (see the `yaver-backend` README).
2. In this folder:
   ```bash
   flutter pub get
   flutter run
   ```
   The app reaches the backend at `http://10.0.2.2:8080/` on the Android emulator and `http://localhost:8080/` on the iOS simulator.
   For another server: `flutter run --dart-define=BASE_URL=https://your-server/` (must end with `/`).

Generated files (`*.g.dart`, `injection.config.dart`, `lib/l10n/app_localizations*.dart`) are committed.
After changing a model, provider or endpoint, regenerate them:
```bash
dart run build_runner build --delete-conflicting-outputs
```

## Tests
```bash
flutter test
```

## Status
Work in progress.
