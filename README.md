# Library Management — Flutter App

Flutter + **Riverpod** (chosen over Bloc for this interview — less boilerplate per feature,
and `AsyncValue` maps directly onto "loading / data / error" without writing custom state
classes for every notifier). Strict Clean Architecture: Domain layer has zero Flutter/HTTP
imports, Data layer has zero widget imports, Presentation layer never touches `http` or SQL.

## Folder Structure

```
lib/
├── main.dart                     # ProviderScope, MaterialApp, AuthGate (login vs home routing)
├── core/                          # Shared across all features
│   ├── constants/api_constants.dart      # Base URL + endpoint paths
│   ├── error/
│   │   ├── failures.dart                   # Result<T> (Success/ResultFailure) + Failure + FailureType
│   │   ├── exceptions.dart                  # ApiException (network-layer only)
│   │   └── failure_mapper.dart               # ApiException -> Failure, shared by every repo impl
│   ├── network/
│   │   ├── api_client.dart                   # http wrapper: base URL, auth header, envelope parsing
│   │   └── token_storage.dart                 # JWT persistence (SharedPreferences)
│   ├── providers/core_providers.dart           # apiClientProvider, tokenStorageProvider
│   └── usecase/usecase.dart                     # UseCase<Type, Params> base contract
└── features/
    ├── home_shell.dart             # Bottom-nav shell hosting Browse + My Books tabs
    ├── auth/
    │   ├── domain/                   # UserEntity, AuthSession, AuthRepository (abstract), LoginUseCase
    │   ├── data/                      # UserModel, AuthSessionModel, AuthRemoteDataSource, AuthRepositoryImpl
    │   └── presentation/               # auth_provider.dart (DI + AuthNotifier), LoginScreen
    ├── books/
    │   ├── domain/                   # BookEntity (isAvailable), IssueResultEntity, BookRepository,
    │   │                                SearchBooksUseCase, IssueBookUseCase, ReturnBookUseCase
    │   ├── data/                      # BookModel, IssueResultModel, BookRemoteDataSource, BookRepositoryImpl
    │   └── presentation/               # book_provider.dart (BookSearchNotifier + BookActionNotifier),
    │                                      BookSearchScreen, BookListItem
    └── tracking/                      # "user profile/dashboard" feature
        ├── domain/                   # IssuedBookEntity, TrackingRepository, GetBorrowedBooksUseCase
        ├── data/                      # IssuedBookModel, TrackingRemoteDataSource, TrackingRepositoryImpl
        └── presentation/               # tracking_provider.dart (BorrowedBooksNotifier), DashboardScreen
```

Every feature follows the same four-file chain in each layer:
**Domain**: `entity → repository (abstract) → use case`
**Data**: `model (extends entity) → remote data source → repository impl (implements the abstract contract)`
**Presentation**: `providers (DI wiring + Riverpod notifier) → screen/widgets`

The dependency rule is enforced by import direction only — Domain never imports Data or
Presentation; Data imports Domain (to implement its contracts); Presentation imports both.

## Key design decisions

- **`Result<T>` instead of throwing.** Every repository method returns `Future<Result<T>>`
  (`Success<T>` or `ResultFailure<T>`), hand-rolled with a `sealed class` instead of pulling in
  `dartz`/`fpdart` — keeps the dependency list minimal. Exceptions are caught and converted to
  `Failure` at the repository boundary; nothing above that layer ever catches a raw exception.
- **Availability check happens twice, on purpose.** `IssueBookUseCase` checks
  `book.isAvailable` against the in-memory entity first (instant "Not Available" feedback with
  no network call if the visible list is current), then still calls the server, which is the
  authoritative check inside a DB transaction (in case another user just took the last copy).
  The backend's exact message ("Not Available", "You already have this book issued") flows
  straight through to the SnackBar via `Failure.message` — no re-mapping needed.
- **Two features, one shared refresh.** `BookActionNotifier` (in the books feature) calls
  `ref.read(borrowedBooksProvider.notifier).refresh()` after a successful issue/return, so the
  dashboard updates immediately without the two features importing each other's internals —
  they only share the provider reference.
- **`userId` never appears in a request body.** Every authenticated call relies on the JWT
  the `ApiClient` attaches automatically; the backend derives the user from the token.

## Setup

This repo ships `lib/` and `pubspec.yaml` only — no `android/`/`ios/` platform folders, since
those are best generated fresh by the Flutter tool for your SDK version:

```bash
flutter create --project-name library_app .   # generates android/, ios/, etc. around the existing lib/
flutter pub get
flutter run
```

### Pointing at the backend

Edit `lib/core/constants/api_constants.dart`:
- **Android emulator** → `http://10.0.2.2:4000/api` (already the default — `10.0.2.2` is the
  emulator's alias for your host machine's `localhost`)
- **iOS simulator** → `http://localhost:4000/api`
- **Physical device** → `http://<your-machine's-LAN-IP>:4000/api` (device and machine must be
  on the same network)

Android blocks plaintext HTTP by default from API 28+. For local testing against the
non-HTTPS backend, add to `android/app/src/main/AndroidManifest.xml`:
```xml
<application android:usesCleartextTraffic="true" ...>
```
(Not needed on the iOS simulator or web.)

Start the backend first (`npm start` in `library-backend/`, or `npm run seed && npm start` if
you haven't seeded it yet), then run the app and log in with `aditi@example.com` / `password123`.

## What I'd add for production

- `flutter_secure_storage` instead of `SharedPreferences` for the JWT (Keychain/Keystore-backed)
- A `GET /me` endpoint so `_restoreSession()` can rehydrate the full `UserEntity` on cold start,
  not just a placeholder
- Golden/widget tests per screen, and unit tests per use case (each one is a single pure
  function of `Params -> Result<T>`, trivial to test with a mocked repository)
- `go_router` once there's more than two screens — `AuthGate`'s manual `when()` routing is fine
  at this size but wouldn't scale to deep links or nested navigation
