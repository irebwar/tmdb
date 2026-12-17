# 🎬 TMDB Discover - Flutter Movie Application

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.44.6-02569B?style=for-the-badge&logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.12.2-0175C2?style=for-the-badge&logo=dart" alt="Dart" />
  <img src="https://img.shields.io/badge/Architecture-Clean%20Architecture-success?style=for-the-badge" alt="Architecture" />
  <img src="https://img.shields.io/badge/State%20Management-BLoC%20%2F%20Cubit-blueviolet?style=for-the-badge" alt="BLoC" />
  <img src="https://img.shields.io/badge/Offline%20DB-SQLite%20(sqflite)-4479A1?style=for-the-badge&logo=sqlite" alt="SQLite" />
  <img src="https://img.shields.io/badge/Tests-16%20Passed-brightgreen?style=for-the-badge" alt="Tests" />
</p>

An enterprise-grade, modern Flutter application built for the **TMDB Mobile Developer Challenge**. The project demonstrates academic-level **Clean Architecture (Feature-First)**, reactive **BLoC State Management**, **SQLite offline persistence**, **Dark/Light/System multi-theme support**, and strict adherence to software engineering best practices.

---

## 📸 Visual Showcase (App Screenshots)

<div align="center">

### 🌓 Design System & Discovery
| Trending (Dark Theme) | Trending (Light Theme) | Theme Selector Modal |
|:---:|:---:|:---:|
| <img src="assets/image/trending_dark.jpg" width="240" alt="Trending Movies Dark Mode" /> | <img src="assets/image/trending_light.jpg" width="240" alt="Trending Movies Light Mode" /> | <img src="assets/image/theme_selector.jpg" width="240" alt="Theme Selector Modal" /> |
| *Deep Obsidian & Indigo theme* | *Crisp Slate & High-contrast theme* | *System / Dark / Light switcher* |

### ⚡ Search, Offline Watchlist & Error Handling
| Live Debounced Search | Offline SQLite Watchlist | Network Error & Retry |
|:---:|:---:|:---:|
| <img src="assets/image/search_movies.jpg" width="240" alt="Search Movies with Results" /> | <img src="assets/image/watchlist_offline.jpg" width="240" alt="Offline SQLite Watchlist" /> | <img src="assets/image/network_error.jpg" width="240" alt="Network Error Retry State" /> |
| *Instant 400ms debounced queries* | *Persistent without internet (`sqflite`)* | *Graceful error state with Retry* |

</div>

---

## 📱 Features & Highlights

- **🔥 Screen 1: Trending Movies (Discover)**
  - Browses daily trending movies fetched dynamically from TMDB API (`/trending/movie/day`).
  - **Strict Requirement 2 compliance**: Built entirely on `ListView.builder` for virtualized, memory-efficient rendering.
  - Pull-to-refresh (`RefreshIndicator`).
  - Shimmer skeleton loading effect while fetching.
  - Quick-action watchlist bookmark toggle with live bottom bar badge sync.
  - Hero animation transitions to the detail view.

- **🔍 Screen 2: Real-time Search**
  - Instant title search powered by a custom `Debouncer` (400ms) to prevent excessive API requests.
  - Dedicated states: Initial exploration prompt, Shimmer loading skeleton, "No results found" empty state, and Network error handling.
  - Dynamic result list strictly utilizing `ListView.builder`.

- **📑 Screen 3: Local Offline Watchlist (SQLite Persistence)**
  - **Requirement 10 compliance**: Embedded relational **SQLite** database (`sqflite`).
  - Saved movies remain 100% available when the device is completely offline.
  - Swipe-to-remove (`Dismissible`) with animated red background and **Undo SnackBar**.
  - Dynamic watchlist badge count in the bottom navigation bar.

- **✨ Screen 4: Movie Detail Screen**
  - **Requirement 3 compliance (Lifecycle Management)**:
    - `ScrollController`: Attached with a listener in `initState` to dynamically transition the app bar title when scrolled past the hero banner; cleanly removed and disposed in `dispose()` to prevent memory leaks.
    - `AnimationController`: Spring/bounce animation on the watchlist toggle action button, cleanly disposed to prevent ticker leaks.
  - **Requirement 4 compliance (Notches & Cutouts)**: Fully wrapped with `SafeArea` and adaptive top/bottom padding to respect camera notches, punch-holes, and iOS home indicators.
  - **Offline-First Fallback**: If full online metadata cannot be retrieved while offline, the detail screen seamlessly renders the cached synopsis and movie details with an offline notification banner.

- **🎨 Multi-Theme System (Requirement 11)**
  - Full support for **Dark Mode** (cinematic obsidian & indigo), **Light Mode** (crisp slate & clean contrast), and **System Default**.
  - User preference is saved and restored across sessions using `shared_preferences`.

---

## 🏗️ Architectural Blueprint: Clean Architecture

The project adheres to Uncle Bob's **Clean Architecture (Feature-First)**, enforcing strict separation of concerns, high cohesion, low coupling, and testability.

```
                  ┌─────────────────────────────────────┐
                  │         Presentation Layer          │
                  │ (Screens, Widgets, BLoC / Cubits)   │
                  └──────────────────┬──────────────────┘
                                     │ depends on
                                     ▼
                  ┌─────────────────────────────────────┐
                  │            Domain Layer             │
                  │ (Entities, Use Cases, Repositories) │
                  │     ★ Pure Dart - Zero UI/DB ★      │
                  └──────────────────▲──────────────────┘
                                     │ implemented by
                                     │
                  ┌──────────────────┴──────────────────┐
                  │             Data Layer              │
                  │ (DTO Models, Remote & Local Sources,│
                  │       Repository Implementations)   │
                  └──────────────────▲──────────────────┘
                                     │
                 ┌───────────────────┴───────────────────┐
                 │          Core Infrastructure          │
                 │ (Network/Dio, SQLite/sqflite, DI/GetIt│
                 │      Themes, Error & Failure Types)   │
                 └───────────────────────────────────────┘
```

### 📂 Directory Organization

```
lib/
├── core/                                # Shared infrastructure & utilities
│   ├── constants/                       # API endpoints, image helpers, color tokens
│   ├── database/                        # SQLite DatabaseHelper (schema, CRUD, migrations)
│   ├── di/                              # Dependency Injection via GetIt
│   ├── error/                           # Typed Exceptions & Domain Failures
│   ├── network/                         # Dio ApiClient with bearer authentication & error mapping
│   ├── theme/                           # Light/Dark ThemeData and ThemeCubit
│   └── utils/                           # Search Debouncer
│
├── features/
│   └── movies/                          # Feature-First Movies module
│       ├── domain/                      # Enterprise Business Rules (Pure Dart)
│       │   ├── entities/                # Movie & MovieDetail (Immutable with Equatable)
│       │   ├── repositories/            # MovieRepository interface
│       │   └── usecases/                # Single-responsibility Use Cases
│       ├── data/                        # Data access & mapping
│       │   ├── datasources/             # Remote (Dio) & Local (SQLite) sources
│       │   ├── models/                  # MovieModel & MovieDetailModel (DTOs)
│       │   └── repositories/            # MovieRepositoryImpl
│       └── presentation/                # UI & State Management
│           ├── blocs/                   # TrendingBloc, SearchBloc, WatchlistBloc, DetailBloc
│           ├── screens/                 # Trending, Search, Watchlist, Detail, MainNavigation
│           └── widgets/                 # MovieCard, MovieListShimmer, ErrorWidget, etc.
│
└── main.dart                            # Application root with MultiBlocProvider & DI
```

---

## 🧠 State Management Rationale: Why BLoC?

For this challenge, **BLoC (Business Logic Component)** was chosen as the primary state management pattern for the following architectural reasons:

1. **Predictability & Unidirectional Data Flow (UDF)**:
   - Events are dispatched into the BLoC, business logic / use cases execute, and immutable states are emitted. UI reacts strictly as a pure reflection of the current state.
2. **Strict Separation of Concerns**:
   - UI widgets know nothing about HTTP clients, JSON parsing, or SQLite queries. They only emit events (e.g., `FetchTrendingMovies`, `SearchQueryChanged`) and rebuild on state changes (`TrendingLoading`, `TrendingLoaded`).
3. **100% Deterministic Unit Testing**:
   - With `bloc_test`, transitions can be tested declaratively (`build`, `act`, `expect`, `verify`) without running a device or emulator.
4. **Enterprise Industry Standard**:
   - BLoC is the recognized gold standard in enterprise Flutter engineering for large-scale, high-concurrency apps.

---

## 📋 Requirement Compliance Matrix

| # | Requirement | Implementation Verification |
|---|---|---|
| **1** | **Null Safety** | Sound Null Safety enabled (`sdk: ^3.12.2`). All models defensively handle nullable JSON fields (`poster_path`, `vote_average`, etc.). |
| **2** | **ListView.builder** | All dynamic movie feeds (`TrendingMoviesScreen`, `SearchMoviesScreen`, `WatchlistScreen`, `MovieListShimmer`) strictly use `ListView.builder`. |
| **3** | **Detail Screen Lifecycle** | `MovieDetailScreen` initializes `ScrollController` & `AnimationController` in `initState()`, removes scroll listeners, and disposes both controllers in `dispose()`. |
| **4** | **Hardware Notches / Cutouts** | Wrapped with `SafeArea` across top app bars, bottom bars, back buttons, and floating action buttons to adapt seamlessly to notches & cutouts. |
| **5** | **Loading, Empty & Error States** | Handled with `MovieListShimmer` (skeleton loading), `EmptyStateWidget` (custom empty illustration), and `NetworkErrorWidget` (with Retry button). |
| **6** | **README.md Documentation** | Comprehensive documentation detailing execution, architecture, state management rationale, and test procedures. |
| **7** | **Version Control** | Clean Git structure with gitignore protecting API keys, `.env.example`, and structured commit history. |
| **8** | **Flutter 3.32+ & Dart 3.8+** | Built and tested on Flutter 3.44.6 & Dart 3.12.2. |
| **9** | **Code Formatting** | Fully formatted with `dart format .` and zero warnings on `flutter analyze`. |
| **10**| **Offline Persistence** | SQLite database via `sqflite` persists watchlist movies locally for full offline availability. |
| **11**| **Dark / Light / System Theme** | Managed by `ThemeCubit`, switchable via modal sheet, and persisted across app restarts via `shared_preferences`. |

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.32.0 or newer)
- [Dart SDK](https://dart.dev/get-dart) (version 3.8.0 or newer)
- An active Android Emulator, iOS Simulator, or physical device

### 1. Clone the Repository

```bash
git clone https://github.com/irebwar/tmdb.git
cd tmdb
```

### 2. Configure TMDB API Key

Copy `.env.example` to `.env`:

```bash
cp .env.example .env
```

Add either your TMDB v3 API Key or TMDB v4 Read Access Token inside `.env` (which is ignored by `.gitignore`):

```env
TMDB_API_KEY=your_tmdb_v3_api_key_here
# Or use a v4 Read Access Token instead:
# TMDB_ACCESS_TOKEN=your_v4_read_access_token_here
```

> **Note**: Pass your credentials from `.env` or directly at compile time:
> ```bash
> flutter run --dart-define-from-file=.env
> # or
> flutter run --dart-define=TMDB_API_KEY="YOUR_API_KEY"
> ```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the Application

```bash
flutter run --dart-define-from-file=.env
```

---

## 🧪 Testing & Verification

The project includes an extensive test suite covering models, use cases, BLoCs, and widgets using `mocktail` and `bloc_test`.

### Run All Unit & Widget Tests

```bash
flutter test
```

Expected output:
```
00:02 +16: All tests passed!
```

### Run Static Analysis

```bash
flutter analyze
```

Expected output:
```
Analyzing tmdb...
No issues found!
```

### Format Code

```bash
dart format .
```

---

## 📦 Key Packages Used

| Package | Version | Purpose |
|---|---|---|
| [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) | `^8.1.6` | Reactive State Management & BLoC Pattern |
| [`get_it`](https://pub.dev/packages/get_it) | `^8.0.3` | Fast Service Locator for Dependency Injection |
| [`equatable`](https://pub.dev/packages/equatable) | `^2.0.7` | Value equality for immutable states & entities |
| [`dio`](https://pub.dev/packages/dio) | `^5.7.0` | Powerful HTTP client with interceptors & timeouts |
| [`sqflite`](https://pub.dev/packages/sqflite) | `^2.4.1` | Local SQLite database for offline watchlist persistence |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | `^2.3.5` | Key-value storage for active theme mode |
| [`cached_network_image`](https://pub.dev/packages/cached_network_image) | `^3.4.1` | Network image caching with placeholder & error widgets |
| [`shimmer`](https://pub.dev/packages/shimmer) | `^3.0.0` | Sleek skeleton loading placeholder animations |
| [`bloc_test`](https://pub.dev/packages/bloc_test) | `^9.1.7` | Declarative BLoC testing library |
| [`mocktail`](https://pub.dev/packages/mocktail) | `^1.0.4` | Null-safe mocking library for unit tests |

---

## 📝 License & Attribution

This project is released under the [MIT License](LICENSE) and created as a technical showcase for the TMDB Mobile Developer Challenge. Movie data provided by [The Movie Database (TMDB)](https://www.themoviedb.org/).