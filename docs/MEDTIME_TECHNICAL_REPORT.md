# MedTime — Complete Software Project Technical Report

**Project:** `medtime` (`1.0.0+1`)  
**Platform:** Android (Flutter / Dart; iOS plugin config partially prepared, `ios/` folder not yet generated)  
**Environment Verified:** Flutter `3.47.3` (stable) • Dart `3.13.3` • DevTools `2.60.0`  
**Analysis Basis:** Direct inspection of every file in `lib/`, `test/`, `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `android/app/build.gradle.kts`, and `android/app/src/main/AndroidManifest.xml`.

> [!NOTE]
> This report reflects the **actual current working tree** of the project (including SQLite schema **v3**, Settings persistence, Profile editing, Edit Medicine, Notifications, `DueDosePopup`, and the 13 passing automated tests). Unimplemented UI placeholders are explicitly labeled **Not implemented**.

---

## 1. Project Overview

### Project Name & Purpose
**MedTime** is an offline-first mobile medicine reminder application built in **Flutter**. It began as a Flutter port of a mobile HTML/CSS prototype (`description: "MedTime - medicine reminder app (Flutter port of the HTML prototype)."`) and has been extended with local SQLite persistence, scheduled local notifications with a background **Taken** action, in-app missed-dose reminders, user profile editing, persistent app settings, and a developer API practice screen.

### Problem Statement
Patients and supplement users often forget scheduled doses, mix up dosages/instructions, or lose track of whether they already took a medicine today. Simple phone alarms do not understand medical schedules (every X days, every X hours, specific weekdays, start/end dates) or keep a dose history log.

### Main Objectives
1. Provide a clean, mobile-first interface to manage medicines and supplements.
2. Support flexible repeating schedules (`daily`, `weekdays`, `everyXDays`, `everyXHours`, `once`) with optional start/end dates and instructions.
3. Persist all medicines, dose logs, user profile, and preferences locally on the device using **SQLite** (no internet required).
4. Deliver timely **local push notifications** with a quick **Taken** action that works even when the app is closed.
5. Track adherence via daily progress on **Home** and weekly adherence on **History**.

### Target Users
- Individuals taking daily prescription medications or vitamins/supplements.
- Caregivers managing a simple local medicine plan on a single phone (no multi-user accounts).
- CS students / evaluators inspecting a clean Flutter + SQLite + local notifications project.

### Technologies & Languages
- **Dart** (`>=3.4.0 <4.0.0` declared in `pubspec.yaml`, locked SDK `>=3.13.0 <4.0.0`)
- **Flutter** (Material 3 UI framework, `3.47.3`)
- **SQLite** via `sqflite` (`2.4.7`)
- **Kotlin** (minimal Android host `MainActivity.kt`) & **Gradle Kotlin DSL** (`build.gradle.kts`)
- **XML** (`AndroidManifest.xml`, Android launch drawables/styles)
- **Key Packages:** `go_router`, `intl`, `path`, `flutter_local_notifications`, `timezone`, `flutter_timezone`, `http`, `flutter_lints`

### Main Features & Status

| Feature | Status | Implementation |
| :--- | :--- | :--- |
| Splash screen → Home | Implemented | `SplashScreen` (1.8 s timer) → `/home` |
| Add medicine (all 5 schedule types) | Implemented | `AddMedicineScreen` → `MedicineStore.save()` |
| Edit medicine (keeps history) | Implemented | `AddMedicineScreen(medicineId: id)` via `/medicines/:id/edit` |
| End date & instruction fields | Implemented | Optional pickers/fields in `AddMedicineScreen` |
| Delete medicine (cascades logs) | Implemented | `MedicineDetailsScreen._delete()` + `ON DELETE CASCADE` |
| Search & A–Z / Z–A sort | Implemented | `MedicinesScreen` |
| Mark next dose taken (in-app) | Implemented | `MedicineDetailsScreen._markTaken()` |
| Scheduled local notifications | Implemented | `NotificationService` (up to 60 upcoming, 30-day window) |
| Background **Taken** notification action | Implemented | `onNotificationAction()` + `IsolateNameServer` |
| Missed-dose popup dialog | Implemented | `DueDosePopup` + `medtime_popups.db` |
| Weekly adherence & daily history | Implemented | `HistoryScreen` (tracks midnight rollover) |
| View & edit user profile | Implemented | `ProfileScreen` + `EditProfileScreen` (SQLite `profile` table) |
| Persistent settings (wired live) | Implemented | `SettingsScreen` + `SettingsStore` (SQLite `settings` table) |
| GET / POST API practice screen | Implemented | `ApiPracticeScreen` + `ApiService` (JSONPlaceholder) |
| Skip / Undo doses from Details/History | **Not implemented** | Only `DueDosePopup` supports **Skip**; no Undo |
| Browse past weeks/months in History | **Not implemented** | Calendar icon & `"This month"` header are static |
| Home notification bell inbox | **Not implemented** | Bell icon has hardcoded dot and empty `onTap` |
| Authentication / Log out / Help / About | **Not implemented** | Demo snackbar or static rows in `ProfileScreen` |
| Cloud sync / backend server | **Not implemented** | Offline-first SQLite only |
| iOS native project folder | **Not implemented** | Only `android/` exists on disk |

### Project Scope & Limitations
MedTime is a **single-device, single-user, offline-first** Android medicine reminder app. It does not perform cloud backup, user authentication, multi-profile management, or medical drug-interaction checks.

---

## 2. Technology Stack Analysis

| Category | Technology | Role in MedTime | Why It Is Used |
| :--- | :--- | :--- | :--- |
| Programming Language | Dart `3.13.3` | All app logic, UI, models, services, tests | Required by Flutter; null-safe, strongly typed, compiles to native ARM |
| UI Framework | Flutter `3.47.3` (Material 3) | Cross-platform widgets, theming, layout, animations | Fast UI development with consistent design tokens (`AppTheme`, `AppColors`) |
| Routing | `go_router` `14.8.1` | Declarative URL-style routing + `ShellRoute` | Clean nested navigation with persistent bottom nav bar & path parameters (`/medicines/:id`) |
| State Management | `ChangeNotifier` + `ListenableBuilder` | Reactive global stores (`MedicineStore`, `ProfileStore`, `SettingsStore`) | Built into Flutter; zero external boilerplate for a small/medium app |
| Local Database | `sqflite` `2.4.7` + `path` `1.9.1` | Embedded relational SQLite storage (`medtime.db`, `medtime_popups.db`) | Reliable offline structured storage with transactions & foreign-key cascades |
| Notifications | `flutter_local_notifications` `22.3.3` | Local scheduled reminders + action buttons | Schedules alarms directly on Android/iOS OS without a server |
| Time Zones | `timezone` `0.11.2` + `flutter_timezone` `5.1.1` | Device local timezone lookup & `TZDateTime` | Ensures `zonedSchedule` fires at the correct local wall-clock time |
| Formatting | `intl` `0.19.0` | Date/time formatting (`DateFormat`) | Consistent 12h/24h time labels and readable date strings |
| Networking | `http` `1.6.0` | HTTP `GET` and `POST` requests | Used by `ApiService` for the JSONPlaceholder practice screen |
| Android Host | Kotlin / Gradle KTS / Desugaring (`desugar_jdk_libs:2.1.4`) | Android app wrapper, Java 17 + time API desugaring | Core library desugaring is required by `flutter_local_notifications` |
| Static Analysis & Tests | `flutter_lints` `4.0.0`, `flutter_test` | Lint rules, unit tests, widget tests | Catches bugs, unused imports, and layout regressions early |
| Backend | **None** (local SQLite only; sample REST test uses JSONPlaceholder) | No production backend exists | Offline-first mobile architecture |

---

## 3. Complete Project File Structure

```text
medtime/
├── analysis_options.yaml          # Dart analyzer & flutter_lints config
├── pubspec.yaml                   # Declared dependencies, SDK range, metadata
├── pubspec.lock                   # Exact resolved dependency versions
├── README.md                      # Basic run instructions & HTML->Flutter map
├── android/
│   └── app/
│       ├── build.gradle.kts       # Android SDK, Java 17, desugaring, signing
│       └── src/main/
│           ├── AndroidManifest.xml          # Permissions & notification receivers
│           ├── kotlin/com/example/medtime/
│           │   └── MainActivity.kt          # Default FlutterActivity entry point
│           └── res/                         # Launch backgrounds, icons, themes
├── lib/
│   ├── main.dart                  # App entry point, startup init, MedTimeApp
│   ├── models/
│   │   ├── app_settings.dart      # AppSettings model + SQLite JSON mapping
│   │   ├── dose.dart              # Dose view model + dosesFor() generator
│   │   ├── medicine.dart          # Medicine, DoseLog, enums + JSON serialization
│   │   ├── medicine_labels.dart   # Display labels, icons, 12h/24h timeLabel()
│   │   ├── sample_data.dart       # Initial seed medicines (+ 2 unused helpers)
│   │   ├── schedule.dart          # Schedule model + UTC occurrencesOn() engine
│   │   └── user_profile.dart      # UserProfile model + ProfileValidators
│   ├── router/
│   │   └── app_router.dart        # AppRoutes, GoRouter config, goBack() helper
│   ├── services/
│   │   ├── api_service.dart       # Sample GET/POST client (JSONPlaceholder)
│   │   ├── database_service.dart  # All SQLite CRUD & migrations for medtime.db
│   │   ├── medicine_store.dart    # ChangeNotifier store for medicines & logs
│   │   ├── notification_service.dart # OS alarm scheduling & background action
│   │   ├── profile_store.dart     # ChangeNotifier store for UserProfile
│   │   └── settings_store.dart    # ChangeNotifier store for AppSettings
│   ├── theme/
│   │   ├── app_colors.dart        # Color tokens & AppShadows
│   │   ├── app_icons.dart         # Centralized Material icon map
│   │   ├── app_text.dart          # Typography scale (h1, h2, sub, eyebrow, link)
│   │   └── app_theme.dart         # Material 3 ThemeData.light
│   ├── widgets/
│   │   ├── app_card.dart          # AppCard, MedRow, TimePill, StatusChip
│   │   ├── app_icon_button.dart   # 42x42 bordered icon button + optional dot
│   │   ├── buttons.dart           # PrimaryButton, SecondaryButton, AddMedicineFab
│   │   ├── due_dose_popup.dart    # Global missed-dose monitor & AlertDialog
│   │   ├── form_widgets.dart      # LabeledField, ChoiceGroup, AppDropdown, PickerField
│   │   ├── hero_card.dart         # Gradient progress card (Home & History)
│   │   ├── list_row.dart          # ListRow + rowsWithoutLastDivider()
│   │   ├── page_scaffold.dart     # PageScaffold, AppTopBar, BrandTitle
│   │   ├── quick_card.dart        # QuickCard + 2-column QuickGrid
│   │   └── section_header.dart    # SectionHeader with Expanded title & padded action
│   └── screens/
│       ├── splash_screen.dart     # 1.8 s gradient intro screen
│       ├── main_shell.dart        # Scaffold + persistent bottom navigation bar
│       ├── home_screen.dart       # Daily progress, quick stats, upcoming doses
│       ├── medicines_screen.dart  # Searchable, sortable active medicine list
│       ├── medicine_details_screen.dart # Full details, Mark Taken, Edit, Delete
│       ├── add_medicine_screen.dart # Add & Edit medicine form
│       ├── history_screen.dart    # Weekly adherence card + day selector + logs
│       ├── profile_screen.dart    # Profile overview, edit entry, preferences menu
│       ├── edit_profile_screen.dart # Validated profile editing form
│       ├── settings_screen.dart   # Notification, sound, vibration, format, week start
│       └── api_practice_screen.dart # Developer GET/POST test UI
└── test/
    ├── models_test.dart           # 12 unit tests (Schedule, Dose, Validators, Labels, Settings)
    └── widget_test.dart           # 1 end-to-end widget smoke test
```

### Detailed File-by-File Map

| File (Lines) | Purpose & Contents | Connects To / Used By |
| :--- | :--- | :--- |
| `lib/main.dart` (66) | `main()` startup sequence, `MedTimeApp` root widget (430px max-width wrapper + `DueDosePopup`) | Initializes `NotificationService`, `SettingsStore`, `MedicineStore`, `ProfileStore`; passes `appRouter`, `AppTheme.light` |
| `lib/models/medicine.dart` (88) | `MedicineType`, `DoseUnit`, `MedicineCategory`, `DoseStatus` enums; `Medicine` & `DoseLog` with `toJson()`/`fromJson()` | Imported by `dose.dart`, `sample_data.dart`, `medicine_labels.dart`, `database_service.dart`, stores, screens |
| `lib/models/schedule.dart` (64) | `ScheduleKind` enum & `Schedule` class with constructor invariants and UTC-safe `occurrencesOn()` | Re-exported by `medicine.dart`; used in `AddMedicineScreen`, `MedicineLabels`, tests |
| `lib/models/dose.dart` (27) | `Dose` view model pairing `Medicine`, scheduled `DateTime`, and optional `DoseLog`; `dosesFor()` sorter/matcher | Used by `MedicineStore`, `NotificationService`, `DueDosePopup`, `HistoryScreen` |
| `lib/models/medicine_labels.dart` (70) | Extension `MedicineLabels` (`typeLabel`, `unitLabel`, `dose`, `frequencyLabel`, `icon`, `nextDose`, `nextDoseLabel`) + `timeLabel()` | Reads `SettingsStore` for 12h/24h; used by `HomeScreen`, `MedicinesScreen`, `MedicineDetailsScreen`, `HistoryScreen`, `DueDosePopup`, `NotificationService` |
| `lib/models/user_profile.dart` (44) | `UserProfile` DTO & `ProfileValidators` (`name`, `email`, optional `phone`) | Used by `DatabaseService`, `ProfileStore`, `EditProfileScreen`, `models_test.dart` |
| `lib/models/app_settings.dart` (31) | `AppSettings` DTO (`remindersEnabled`, `soundEnabled`, `vibrationEnabled`, `timeFormat`, `firstDayOfWeek`) | Used by `DatabaseService`, `SettingsStore`, `NotificationService`, `SettingsScreen` |
| `lib/models/sample_data.dart` (73) | `sampleMedicines` (4 demo rows seeded on DB creation); unused `medicineById` & `sampleDoseLogs` | Imported only by `DatabaseService._create()` |
| `lib/router/app_router.dart` (135) | `AppRoutes` constants, `GoRouter` config (`/` + `ShellRoute` with 10 child routes), `goBack()` helper | Used by `main.dart`, `MainShell`, `DueDosePopup`, all navigating screens |
| `lib/services/database_service.dart` (161) | Singleton SQLite gateway for `medtime.db` (schema v3: `medicines`, `dose_logs`, `profile`, `settings`) | Called by `MedicineStore`, `ProfileStore`, `SettingsStore`, `DueDosePopup`, `onNotificationAction()` |
| `lib/services/medicine_store.dart` (88) | In-memory `ChangeNotifier` holding `_medicines` & `_logs`; `dueDoses()`, `load()`, `save()`, `delete()`, `markTaken()`, `markNextDoseTaken()`, `rescheduleReminders()` | Observed by `HomeScreen`, `MedicinesScreen`, `MedicineDetailsScreen`, `HistoryScreen`, `DueDosePopup` |
| `lib/services/profile_store.dart` (19) | In-memory `ChangeNotifier` for `UserProfile` | Observed by `ProfileScreen`, read/saved by `EditProfileScreen` |
| `lib/services/settings_store.dart` (22) | In-memory `ChangeNotifier` for `AppSettings`; triggers `MedicineStore.rescheduleReminders()` on save | Observed by `HomeScreen`, `MedicinesScreen`, `MedicineDetailsScreen`, `HistoryScreen`, `MedicineLabels`, `SettingsScreen` |
| `lib/services/notification_service.dart` (152) | Initializes time zones, `ReceivePort`, plugin, permissions; serialized `reschedule()`; top-level `onNotificationAction()` isolate entry point | Called by `main.dart`, `MedicineStore`; observed by `main.dart` (`doseLogged`) and `DueDosePopup` (`tapped`) |
| `lib/services/api_service.dart` (46) | Static `getPost()` and `createPost()` calling JSONPlaceholder | Called only by `ApiPracticeScreen` |
| `lib/screens/splash_screen.dart` (94) | Branded gradient splash with 1.8 s timer redirecting to `/home` | Route `/` |
| `lib/screens/main_shell.dart` (84) | `Scaffold` hosting child route and 4-tab bottom navigation bar | `ShellRoute` builder in `app_router.dart` |
| `lib/screens/home_screen.dart` (125) | Daily adherence `HeroCard`, active/upcoming `QuickGrid`, next 2 upcoming doses, latest taken dose | Route `/home` |
| `lib/screens/medicines_screen.dart` (95) | Live search field, A–Z / Z–A toggle sort, list of active medicines | Route `/medicines` |
| `lib/screens/medicine_details_screen.dart` (186) | Icon header, dose/frequency cards, next reminder, schedule info, Mark Completed, Edit, Delete | Route `/medicines/:id` |
| `lib/screens/add_medicine_screen.dart` (371) | Dual-mode form (Add or Edit via `medicineId`), validation, date/time pickers, conditional weekday/interval controls | Routes `/add-medicine` & `/medicines/:id/edit` |
| `lib/screens/history_screen.dart` (190) | Weekly adherence `HeroCard`, 7-day strip (Mon or Sun start), day's dose cards | Route `/history` |
| `lib/screens/profile_screen.dart` (139) | Avatar header, tappable info rows, Edit link, Preferences links, Log out demo button | Route `/profile` |
| `lib/screens/edit_profile_screen.dart` (134) | `Form` with live validation for name, email, and optional phone | Route `/edit-profile` |
| `lib/screens/settings_screen.dart` (207) | Switches (reminders, sound, vibration), dropdowns (time format, first day), Save button, API Practice entry | Route `/settings` |
| `lib/screens/api_practice_screen.dart` (95) | Plain Material buttons to test `ApiService.getPost()` and `createPost()` with loading/error states | Route `/api-practice` |
| `lib/widgets/due_dose_popup.dart` (217) | Lifecycle observer + 10 s periodic timer checking missed doses in last 12 h; records shown keys in `medtime_popups.db` | Wraps `MaterialApp.router` child in `main.dart` |
| `lib/widgets/*` (remaining 9 files) | Design-system UI components ported from the HTML prototype | Reused across all screens (except `ApiPracticeScreen`) |
| `lib/theme/*` (4 files) | Color tokens, shadows, icon map, text styles, Material 3 `ThemeData` | Used globally across UI |
| `test/models_test.dart` (190) | 12 unit tests covering core logic | Verified by `flutter test` |
| `test/widget_test.dart` (29) | Widget test verifying Splash → Home → Profile → Edit Profile → Settings | Verified by `flutter test` |

---

## 4. System Architecture

MedTime uses a **Layered Local-First Singleton-Store Architecture** (Presentation → Routing → State Stores → Domain Models → Services / OS & SQLite).

- **Presentation Layer (`lib/screens/`, `lib/widgets/`, `lib/theme/`):** Pure Flutter widgets that subscribe to stores via `ListenableBuilder` and send user actions back to stores.
- **Navigation Layer (`lib/router/`):** `GoRouter` with a `ShellRoute` (`MainShell`) so the bottom navigation bar remains visible on all main and sub-pages.
- **State / Business Logic Layer (`lib/services/*_store.dart`, `lib/models/`):** Three singleton `ChangeNotifier` stores keep in-memory state synced with SQLite and broadcast UI updates with `notifyListeners()`.
- **Data & Platform Services Layer (`DatabaseService`, `NotificationService`, `ApiService`):** Encapsulate SQLite I/O, OS alarm scheduling, background isolate IPC, and sample HTTP calls.

### Architecture Diagram

```mermaid
flowchart TD
    subgraph UI["Presentation Layer (lib/screens, lib/widgets, lib/theme)"]
        MainApp["MedTimeApp + DueDosePopup"]
        Shell["MainShell (Bottom Nav)"]
        Screens["11 Screens (Home, Medicines, Details, Add/Edit, History, Profile, EditProfile, Settings, ApiPractice, Splash)"]
    end

    subgraph NAV["Routing Layer (lib/router)"]
        Router["GoRouter (AppRoutes + ShellRoute)"]
    end

    subgraph STATE["State Stores (ChangeNotifier Singletons)"]
        MedStore["MedicineStore"]
        ProfStore["ProfileStore"]
        SetStore["SettingsStore"]
    end

    subgraph DOMAIN["Domain Models (lib/models)"]
        Models["Medicine, Schedule, Dose, DoseLog, UserProfile, AppSettings, MedicineLabels"]
    end

    subgraph SERVICES["Services & External/OS Layer"]
        DB["DatabaseService (medtime.db v3)"]
        PopDB["medtime_popups.db (DueDosePopup)"]
        Notif["NotificationService (Local Alarms + Isolate)"]
        API["ApiService (JSONPlaceholder HTTP)"]
    end

    MainApp --> Router
    Router --> Shell
    Shell --> Screens
    Screens -->|"ListenableBuilder"| MedStore
    Screens -->|"ListenableBuilder"| ProfStore
    Screens -->|"ListenableBuilder"| SetStore
    Screens -->|"GET / POST"| API
    MedStore --> DB
    MedStore --> Notif
    MedStore --> SetStore
    ProfStore --> DB
    SetStore --> DB
    SetStore -->|"rescheduleReminders()"| MedStore
    MainApp --> PopDB
    MainApp --> MedStore
    Notif -->|"background Taken action"| DB
    Notif -->|"IsolateNameServer ping"| MedStore
    MedStore --> Models
    ProfStore --> Models
    SetStore --> Models
```

### How the Application Starts (`main()` in `lib/main.dart`)
1. `WidgetsFlutterBinding.ensureInitialized()` prepares platform channels before async calls.
2. Locks device orientation to portrait (`DeviceOrientation.portraitUp`).
3. Calls `NotificationService.instance.init()` inside `try/catch` (loads timezone database, sets local timezone, creates `ReceivePort` named `'medtime_dose_logged'`, initializes plugin callbacks).
4. Registers a listener on `NotificationService.instance.doseLogged` so any background **Taken** tap reloads `MedicineStore`.
5. Loads `SettingsStore`, `MedicineStore`, and `ProfileStore` from SQLite (each wrapped in `try/catch` so startup cannot hang on DB failure).
6. Calls `runApp(const MedTimeApp())`, wrapping the router in `DueDosePopup` and constraining desktop/tablet width to `maxWidth: 430`.
7. Fires `unawaited(MedicineStore.instance.enableReminders())` to request notification permissions and schedule upcoming alarms in the background without delaying first frame.

---

## 5. Complete Application Working Flow

### 5.1 Startup & Routing Flow
- `GoRouter` starts at `/` (`SplashScreen`).
- `SplashScreen` runs an `1800 ms` `Timer` and executes `context.go(AppRoutes.home)`.
- `MainShell` highlights the active bottom tab using exact string match (`_tabs.indexWhere((t) => t.route == location)`). Sub-pages (`/add-medicine`, `/medicines/:id`, `/medicines/:id/edit`, `/edit-profile`, `/settings`, `/api-practice`) leave all tabs unhighlighted, matching the HTML prototype.
- `DueDosePopup` starts a `2500 ms` delayed first check (waiting for Splash to finish) and then checks every `10 seconds` plus whenever the app resumes (`AppLifecycleState.resumed`).

### 5.2 Step-by-Step Internal Working of Major Operations

1. **Adding or Editing a Medicine (`AddMedicineScreen`):**
   - If `medicineId` is non-null, `initState()` reads `MedicineStore.instance.byId(widget.medicineId)` and pre-fills every controller and selector.
   - User fills name, type, quantity, unit, category, frequency (daily / selected days / every X days / every X hours / once), optional weekday chips or interval, reminder time, start date, optional end date, optional instruction, and optional notes.
   - On submit, `_save()` validates non-empty name, finite positive quantity, interval >= 1, at least 1 weekday (if `weekdays`), and `endDate >= startDate`.
   - Constructs a `Medicine` reusing `existing?.id` (edit) or `DateTime.now().microsecondsSinceEpoch.toString()` (add).
   - Calls `MedicineStore.instance.save(medicine)` → `DatabaseService.saveMedicine()` (runs SQL `UPDATE` first so `dose_logs` are not cascade-deleted; inserts if 0 rows updated) → `MedicineStore.load()` → notifies UI + triggers `rescheduleReminders()` + requests exact alarm permission once per launch.
   - Shows confirmation snackbar and calls `goBack()`.

2. **Marking a Dose Taken (In-App):**
   - User taps **Mark as completed today** on `MedicineDetailsScreen`.
   - `MedicineStore.markNextDoseTaken(id)` finds today's earliest unlogged dose from `dosesOn(DateTime.now())`.
   - If found, inserts a `DoseLog(status: DoseStatus.taken, loggedAt: DateTime.now())` via `ConflictAlgorithm.replace`, reloads the store, notifies listeners, and reschedules remaining notifications.

3. **Marking a Dose Taken from a Closed-App Notification:**
   - Android OS wakes the app in a **background Dart isolate** and invokes `onNotificationAction(response)`.
   - Verifies `actionId == 'taken'` and splits `payload` (`"medicineId|isoScheduledAt"`).
   - Calls `WidgetsFlutterBinding.ensureInitialized()` and `DartPluginRegistrant.ensureInitialized()`.
   - Writes the `DoseLog` directly to SQLite using `DatabaseService.instance.saveDoseLog()`.
   - Sends a `null` ping to `IsolateNameServer.lookupPortByName('medtime_dose_logged')`. If the main app is alive, `doseLogged.value++` triggers `MedicineStore.instance.load()`.

4. **Deleting a Medicine:**
   - User taps the top-right ellipsis button on `MedicineDetailsScreen` and confirms in an `AlertDialog`.
   - Calls `await MedicineStore.instance.delete(m.id)` **first** (so if deletion fails, the user stays on the screen and sees an error snackbar).
   - SQLite deletes the row from `medicines` and automatically cascades removal of matching `dose_logs` via `ON DELETE CASCADE`.
   - Reloads store, cancels/reschedules notifications, navigates back, and shows `"<name> deleted"`.

5. **Editing User Profile:**
   - User taps **Edit** or any of the three rows (**Full name**, **Email address**, **Phone number**) on `ProfileScreen`.
   - `EditProfileScreen` pre-fills controllers from `ProfileStore.instance.profile` and uses `AutovalidateMode.onUserInteraction` with `ProfileValidators`.
   - On **Save Profile**, disables button (`Saving...`), persists single row `id = 1` in `profile`, updates memory state, calls `notifyListeners()`, shows `"Profile updated"`, and navigates back.

6. **Changing Settings:**
   - User toggles **Medicine reminders**, **Reminder sound**, **Vibration**, **Time format**, or **First day of week** on `SettingsScreen`.
   - On **Save Settings**, saves single row `id = 1` in `settings`, updates `SettingsStore`, notifies all listening screens immediately (12h/24h labels and History week start change instantaneously), and calls `MedicineStore.instance.rescheduleReminders()` so OS alarms reflect the new settings.

---

## 6. Complete Data Flow Analysis

### 6.1 Data Journey Summary by Feature

| Feature | Origin | Receiving Screen | Validation | Processing Function | Storage | Retrieval & Display | Update / Delete |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Medicines | User form input / seed data | `AddMedicineScreen` | Name non-empty, qty > 0, interval >= 1, weekdays non-empty, endDate >= startDate | `_save()` → `MedicineStore.save()` | SQLite `medicines` (`schedule` JSON string) + `_medicines` in RAM | `DatabaseService.getMedicines()` → `HomeScreen`, `MedicinesScreen`, `MedicineDetailsScreen` | Edit runs `UPDATE` keeping `dose_logs`; Delete cascades `dose_logs` |
| Dose Logs | In-app button, `DueDosePopup`, or OS notification | `MedicineDetailsScreen`, `_MissedDoseDialog`, `onNotificationAction` | Checks unlogged dose exists / valid payload | `markTaken()` / `saveDoseLog()` | SQLite `dose_logs` + `_logs` in RAM | `DatabaseService.getDoseLogs()` → `dosesFor()` → `HomeScreen`, `HistoryScreen` | Composite PK replace overwrites same dose entry; no delete/undo UI |
| User Profile | User form input | `EditProfileScreen` | `ProfileValidators` (name 2–50, email regex, optional phone 7–15 digits) | `_save()` → `ProfileStore.save()` | SQLite `profile` (`id = 1`) + `_profile` in RAM | `DatabaseService.getProfile()` → `ProfileScreen` | Single row overwritten with `ConflictAlgorithm.replace` |
| App Settings | User switches & dropdowns | `SettingsScreen` | Typed booleans & fixed dropdown options | `_save()` → `SettingsStore.save()` | SQLite `settings` (`id = 1`) + `_settings` in RAM | `DatabaseService.getSettings()` → `MedicineLabels`, `HistoryScreen`, `NotificationService` | Overwrites row `id = 1` and triggers notification reschedule |
| Missed-Popup State | `MedicineStore.dueDoses()` | `DueDosePopup` | Unlogged, `<= 12h` overdue, after medicine creation time | `_check()` | Separate SQLite `medtime_popups.db` (`shown` table) | `db.query('shown')` | `ConflictAlgorithm.ignore` prevents duplicate popups |
| API Practice | JSONPlaceholder REST API | `ApiPracticeScreen` | HTTP status `200` (GET) / `201` (POST) | `ApiService.getPost()` / `createPost()` | Not persisted (ephemeral widget `String result`) | `setState()` displays title or created ID | Replaced on next tap |

### 6.2 Level 0 DFD (Context Diagram)

```mermaid
flowchart LR
    User(("User"))
    OS(("Android / iOS OS\nNotifications & Timezone"))
    ExtAPI(("JSONPlaceholder\nExternal Test API"))
    System["MedTime Application\n(Flutter + SQLite)"]

    User -->|"Medicines, profile, settings,\ndose actions, search/sort"| System
    System -->|"Schedules, adherence progress,\nmissed-dose dialogs, confirmations"| User
    System -->|"Scheduled alarms & channel config"| OS
    OS -->|"Local timezone &\nbackground 'Taken' action"| System
    System -->|"GET /posts/1, POST /posts"| ExtAPI
    ExtAPI -->|"JSON response / HTTP status"| System
```

### 6.3 Level 1 DFD

```mermaid
flowchart TD
    User(("User"))
    OS(("OS Notification\nSystem"))
    ExtAPI(("JSONPlaceholder"))

    P1["1.0 Manage Medicines\n(AddMedicineScreen,\nMedicineStore)"]
    P2["2.0 Generate Schedule\n& Track Doses\n(Schedule, dosesFor)"]
    P3["3.0 Schedule & Handle\nReminders\n(NotificationService,\nDueDosePopup)"]
    P4["4.0 Manage Profile\n(EditProfileScreen,\nProfileStore)"]
    P5["5.0 Manage Settings\n(SettingsScreen,\nSettingsStore)"]
    P6["6.0 API Practice\n(ApiPracticeScreen,\nApiService)"]

    D1[("D1: medicines")]
    D2[("D2: dose_logs")]
    D3[("D3: profile")]
    D4[("D4: settings")]
    D5[("D5: medtime_popups.db")]

    User -->|"Medicine form / delete"| P1
    P1 -->|"INSERT / UPDATE / DELETE"| D1
    D1 --> P2
    User -->|"Mark Taken / Skip"| P2
    P2 -->|"INSERT OR REPLACE"| D2
    D2 --> P2
    P2 -->|"Today/Week progress"| User

    P1 -->|"reschedule"| P3
    P2 -->|"dueDoses()"| P3
    D4 -->|"reminders/sound/vibration"| P3
    P3 -->|"Check/insert shown key"| D5
    P3 -->|"zonedSchedule / cancel"| OS
    OS -->|"onNotificationAction"| P2
    P3 -->|"Missed-dose dialog"| User

    User -->|"Name, email, phone"| P4
    P4 -->|"INSERT OR REPLACE"| D3
    D3 -->|"Profile display"| User

    User -->|"Preferences"| P5
    P5 -->|"INSERT OR REPLACE"| D4
    D4 -->|"12h/24h, week start"| P2
    P5 -->|"rescheduleReminders()"| P3

    User -->|"Tap GET/POST"| P6
    P6 <-->|"HTTP JSON"| ExtAPI
```

### 6.4 Sequence Diagrams

#### A. Add / Edit Medicine Flow

```mermaid
sequenceDiagram
    actor User
    participant Screen as AddMedicineScreen
    participant Store as MedicineStore
    participant DB as DatabaseService (SQLite)
    participant Notif as NotificationService

    User->>Screen: Fill fields & tap Save / Update
    Screen->>Screen: Validate name, qty, interval, weekdays, endDate
    Screen->>Store: save(medicine)
    Store->>DB: saveMedicine(medicine)
    DB->>DB: UPDATE medicines WHERE id = ? (preserves dose_logs)
    alt 0 rows updated (new medicine)
        DB->>DB: INSERT INTO medicines
    end
    DB-->>Store: done
    Store->>DB: getMedicines() & getDoseLogs()
    DB-->>Store: updated lists
    Store->>Screen: notifyListeners()
    Store--)Notif: reschedule(medicines, logs, settings)
    Store--)Notif: enableReminders(exactTime: true)
    Screen->>User: SnackBar + goBack()
```

#### B. Background Notification "Taken" Action Flow

```mermaid
sequenceDiagram
    actor User
    participant OS as Android Notification
    participant BG as onNotificationAction (BG Isolate)
    participant DB as DatabaseService (SQLite)
    participant Main as NotificationService (Main Isolate)
    participant Store as MedicineStore

    User->>OS: Tap "Taken" button on notification
    OS->>BG: Invoke callback(payload: "medId|isoTime")
    BG->>BG: WidgetsFlutterBinding & DartPluginRegistrant init
    BG->>DB: saveDoseLog(DoseLog(status: taken))
    DB-->>BG: saved
    BG->>Main: IsolateNameServer port.send(null)
    Main->>Main: doseLogged.value++
    Main->>Store: load()
    Store->>DB: getMedicines() & getDoseLogs()
    Store->>Store: notifyListeners() & rescheduleReminders()
```

#### C. Save Settings Flow

```mermaid
sequenceDiagram
    actor User
    participant Screen as SettingsScreen
    participant Store as SettingsStore
    participant DB as DatabaseService (SQLite)
    participant MedStore as MedicineStore
    participant Notif as NotificationService

    User->>Screen: Toggle switches / dropdowns & tap Save Settings
    Screen->>Store: save(AppSettings)
    Store->>DB: saveSettings(settings) [id = 1, REPLACE]
    DB-->>Store: saved
    Store->>Store: notifyListeners() (updates 12h/24h & week start live)
    Store--)MedStore: rescheduleReminders()
    MedStore--)Notif: reschedule(medicines, logs, settings)
    Notif->>Notif: Cancel all; stop if !remindersEnabled; else schedule with channelId
    Screen->>User: SnackBar("Settings saved")
```

---

## 7. Database Analysis

### Database Technology & Connection Configuration
- **Engine:** Embedded **SQLite** via `sqflite` (`2.4.7`).
- **Primary Database:** `medtime.db` (opened lazily and cached in `DatabaseService._db`).
  - **Schema Version:** `3`
  - **Foreign Keys:** Enabled on every open via `onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON')`.
  - **Migrations:** `onCreate` builds all 4 tables and seeds `sampleMedicines` (4 demo rows); `onUpgrade` creates `profile` (for v1→v2) and `settings` (for v2→v3); `onOpen` runs `_ensureExtraTables` (`CREATE TABLE IF NOT EXISTS`) to protect against partially migrated or hot-reloaded databases.
- **Secondary Database:** `medtime_popups.db` (version `1`), managed directly inside `DueDosePopup` to remember which missed doses have already popped up.

### Schema & Table Descriptions

#### 1. `medicines` (`medtime.db`)
| Column | SQLite Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | Slug (seed data) or microsecond epoch string (user-added) |
| `name` | `TEXT` | `NOT NULL` | Display name |
| `type` | `TEXT` | `NOT NULL` | `MedicineType.name` (`tablet`, `capsule`, `softgel`, `syrup`, `injection`, `drops`) |
| `category` | `TEXT` | `NOT NULL` | `MedicineCategory.name` (`medication`, `supplement`) |
| `quantity` | `REAL` | `NOT NULL` | Numeric dose quantity |
| `unit` | `TEXT` | `NOT NULL` | `DoseUnit.name` (`tablet`, `capsule`, `softgel`, `ml`, `drops`) |
| `schedule` | `TEXT` | `NOT NULL` | JSON-encoded `Schedule` (`kind`, `times`, `weekdays`, `interval`) |
| `startDate` | `TEXT` | `NOT NULL` | ISO-8601 date string |
| `endDate` | `TEXT` | nullable | Optional ISO-8601 date string |
| `instruction` | `TEXT` | `NOT NULL` | e.g., `"After breakfast"` (defaults to `''`) |
| `notes` | `TEXT` | `NOT NULL` | Free-form notes (defaults to `''`) |

#### 2. `dose_logs` (`medtime.db`)
| Column | SQLite Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `medicineId` | `TEXT` | `NOT NULL`, FK → `medicines(id) ON DELETE CASCADE`, PK part 1 | Links log to its medicine |
| `scheduledAt` | `TEXT` | `NOT NULL`, PK part 2 | Exact scheduled ISO-8601 timestamp |
| `status` | `TEXT` | `NOT NULL` | `DoseStatus.name` (`taken`, `skipped`) |
| `loggedAt` | `TEXT` | `NOT NULL` | Timestamp when user recorded the action |

#### 3. `profile` (`medtime.db`) — Single-row table
| Column | SQLite Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY CHECK (id = 1)` | Guarantees at most 1 user profile row |
| `name` | `TEXT` | `NOT NULL` | Full name |
| `email` | `TEXT` | `NOT NULL` | Email address |
| `phone` | `TEXT` | `NOT NULL` | Optional phone string (`''` when blank) |

#### 4. `settings` (`medtime.db`) — Single-row table
| Column | SQLite Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY CHECK (id = 1)` | Guarantees at most 1 settings row |
| `remindersEnabled` | `INTEGER` | `NOT NULL` | `1` = true, `0` = false |
| `soundEnabled` | `INTEGER` | `NOT NULL` | `1` = true, `0` = false |
| `vibrationEnabled` | `INTEGER` | `NOT NULL` | `1` = true, `0` = false |
| `timeFormat` | `TEXT` | `NOT NULL` | `'12-hour'` or `'24-hour'` |
| `firstDayOfWeek` | `TEXT` | `NOT NULL` | `'Monday'` or `'Sunday'` |

#### 5. `shown` (`medtime_popups.db`)
| Column | SQLite Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `dose` | `TEXT` | `PRIMARY KEY` | `"<medicineId>|<scheduledAtIso>"` |

### Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    MEDICINES {
        TEXT id PK
        TEXT name
        TEXT type
        TEXT category
        REAL quantity
        TEXT unit
        TEXT schedule "JSON string"
        TEXT startDate
        TEXT endDate "nullable"
        TEXT instruction
        TEXT notes
    }

    DOSE_LOGS {
        TEXT medicineId PK, FK
        TEXT scheduledAt PK
        TEXT status
        TEXT loggedAt
    }

    PROFILE {
        INTEGER id PK "CHECK (id = 1)"
        TEXT name
        TEXT email
        TEXT phone
    }

    SETTINGS {
        INTEGER id PK "CHECK (id = 1)"
        INTEGER remindersEnabled
        INTEGER soundEnabled
        INTEGER vibrationEnabled
        TEXT timeFormat
        TEXT firstDayOfWeek
    }

    SHOWN_POPUPS {
        TEXT dose PK "medtime_popups.db"
    }

    MEDICINES ||--o{ DOSE_LOGS : "has logs (ON DELETE CASCADE)"
```

### CRUD Operations & Query Details
- All SQLite calls use parameterized `where` / `whereArgs` or typed `Map<String, Object?>` inserts — zero string concatenation of user input.
- `saveMedicine()` intentionally runs `db.update(...)` first and only calls `db.insert(...)` if `updated == 0`, because `ConflictAlgorithm.replace` in SQLite performs `DELETE` + `INSERT`, which would trigger `ON DELETE CASCADE` and wipe dose history!
- `saveDoseLog()`, `saveProfile()`, and `saveSettings()` safely use `ConflictAlgorithm.replace`.
- `getMedicines()` orders alphabetically by `name`; `getDoseLogs()` orders chronologically by `scheduledAt`.

---

## 8. Backend and Business Logic

There is **no remote backend server**; all business logic lives locally in `lib/models/` and `lib/services/`.

### Core Classes & Responsibilities
- **`Schedule` (`lib/models/schedule.dart`):** Stores immutable sorted `times` (minutes past midnight, `0..1439`), immutable `weekdays` (`1..7`), `kind`, and `interval >= 1`.
  - **`occurrencesOn(day, start, [end])`:** Uses `DateTime.utc(d.year, d.month, d.day)` to compute `since` (calendar day difference), preventing Daylight Saving Time (DST) shifts from corrupting `everyXDays` or `everyXHours` arithmetic.
  - For `everyXHours`, computes `step = interval * 60` and `from = since * 1440`, advances the anchor time `t = times.first` to the first occurrence `>= from` with integer ceiling math, and collects every occurrence `< from + 1440`.
- **`dosesFor()` (`lib/models/dose.dart`):** Expands every medicine's occurrences on `day`, attaches any matching `DoseLog` (matching both `medicineId` and exact `scheduledAt`), and sorts earliest first.
- **`MedicineStore` (`lib/services/medicine_store.dart`):**
  - `dueDoses()` inspects yesterday + today and returns unlogged doses where `at <= now` and `now.difference(at) <= 12 hours`.
  - `markNextDoseTaken(id)` marks today's earliest unlogged dose as `taken` (note: this can match either an earlier unlogged dose today or a future dose later today).
- **`NotificationService` (`lib/services/notification_service.dart`):**
  - Serializes concurrent `reschedule()` calls with a promise-style queue (`_queue = _queue.then(...)`) so canceling and re-adding alarms never interleave.
  - Caps pending alarms at `_maxPending = 60` (matching iOS's 64-notification OS limit) across a 30-day horizon.
  - Builds a dynamic Android channel ID (`dose_reminders_<s|m>_<v|n>`) so changing sound/vibration takes effect on Android 8+ (where existing channels cannot be mutated by apps).
- **Authentication / Authorization:** **Not implemented** (single-device local app).

---

## 9. Frontend and User Interface

### Screen & Route Inventory

| Route | Screen | Tab Active | Purpose |
| :--- | :--- | :--- | :--- |
| `/` | `SplashScreen` | None (outside `ShellRoute`) | Gradient intro screen |
| `/home` | `HomeScreen` | Home | Today's dose progress, counts, next 2 doses, latest taken dose |
| `/medicines` | `MedicinesScreen` | Medicines | Search + A–Z/Z–A sort active medicines |
| `/medicines/:id` | `MedicineDetailsScreen` | None | Full medicine details, Mark Taken, Edit, Delete |
| `/medicines/:id/edit` | `AddMedicineScreen(medicineId)` | None | Edit existing medicine preserving history |
| `/add-medicine` | `AddMedicineScreen()` | None | Create new medicine |
| `/history` | `HistoryScreen` | History | Weekly adherence card, 7-day strip, day activity |
| `/profile` | `ProfileScreen` | Profile | Profile card, tappable info rows, Settings/Help/About/Log out |
| `/edit-profile` | `EditProfileScreen` | None | Validated profile editor |
| `/settings` | `SettingsScreen` | None | Notification, sound, vibration, format, week start, API Practice |
| `/api-practice` | `ApiPracticeScreen` | None | Sample GET/POST test UI |

### Reusable Widgets & Theme
- **Theme (`lib/theme/`):** Teal medical palette (`primary: #147D72`, `background: #F4F7F7`, `text: #172321`, `danger: #D95757`), Material 3 `ThemeData`, centralized `AppIcons` (easy swap to Lucide later), typography tokens in `AppText`.
- **Layout:** `PageScaffold` (sticky 64px `AppTopBar` + scrolling `ListView` + optional floating `AddMedicineFab`), capped at `maxWidth: 430` in `MedTimeApp`.
- **State Binding:** Screens subscribe via `ListenableBuilder` to `MedicineStore`, `ProfileStore`, `SettingsStore`, or `Listenable.merge([...])`.
- **Overflow Safety:** `SectionHeader` wraps titles in `Expanded` with `TextOverflow.ellipsis` and adds 6px tap padding around action links.

---

## 10. API and External Services

Only **one** external service is used, exclusively for developer practice via `ApiPracticeScreen`. Core MedTime functionality makes **zero network requests**.

| Method | Endpoint | Purpose | Request Headers & Body | Expected Status & Handling | Caller |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `GET` | `https://jsonplaceholder.typicode.com/posts/1` | Test retrieving JSON data | None | `200` → parses JSON map, displays `data['title']` | `ApiPracticeScreen.testGet()` |
| `POST` | `https://jsonplaceholder.typicode.com/posts` | Test sending JSON data | `Content-Type: application/json; charset=UTF-8`; body: `{"title":"MedTime","body":"Medicine Reminder Application","userId":1}` | `201` → parses JSON map, displays `data['id']` | `ApiPracticeScreen.testPost()` |

Error handling separates network/parsing exceptions (caught around `http.get`/`http.post`) from non-200/201 HTTP status responses (thrown with the status code preserved).

---

## 11. Security Analysis

| Area | Current State | Risk / Notes | Recommendation |
| :--- | :--- | :--- | :--- |
| Data Storage | Unencrypted local SQLite (`medtime.db`, `medtime_popups.db`) in app sandbox | Low for typical use; readable on rooted devices / backups | Consider `sqlcipher` if storing sensitive PHI later; disable cloud auto-backup if undesired |
| Authentication | None | Single-user device model | Add optional PIN/biometric lock if privacy is needed |
| Input Validation | Validated in `AddMedicineScreen`, `EditProfileScreen` (`ProfileValidators`), and `Schedule` constructor | Good client-side guards | Keep validation; enforce max lengths on medicine `name`/`notes` if needed |
| SQL Injection | Parameterized queries & typed maps only | Low risk | Maintain this pattern |
| API Security | HTTPS to public JSONPlaceholder; no credentials or user data sent | Safe (test only) | Remove/hide `ApiPracticeScreen` in production release builds |
| Android Release Signing | Uses `signingConfigs.getByName("debug")` and `com.example.medtime` | Blocks Play Store publishing | Configure real `applicationId` and release keystore via untracked `key.properties` |
| Permissions | `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM` | Appropriate for reminders + API practice | Remove `INTERNET` if API Practice is removed |

---

## 12. Error Handling and Debugging

- **Startup:** `NotificationService.init()`, `SettingsStore.load()`, `MedicineStore.load()`, and `ProfileStore.load()` are all wrapped in `try/catch` with `debugPrint()`.
- **Forms:** `EditProfileScreen` uses `Form` + `AutovalidateMode.onUserInteraction`; `AddMedicineScreen` validates and shows floating `SnackBar` errors. Both disable their submit button (`Saving...`) while async writes run.
- **Database Errors:** Caught in screens and `_MissedDoseDialog._mark()`, showing user-friendly error messages instead of failing silently.
- **API Errors:** `ApiPracticeScreen` checks `if (!mounted) return;` after every `await` and in `finally`, preventing `setState() called after dispose()` crashes.
- **Remaining Edge Cases / Known Issues:**
  - `DueDosePopup` infers medicine creation time by parsing `medicine.id` as microseconds (fragile if ID format changes).
  - `DueDosePopup` polls every 10 seconds and reads the entire `shown` table each tick.
  - `NotificationService` schedules max 60 notifications / 30 days; heavy multi-dose plans stop notifying sooner if the app is never reopened.
  - `onNotificationAction` opens a second DB connection from a background isolate (normally fine in SQLite, but concurrent writes can contend).
  - `MedicineDetailsScreen._delete()` does not guard against a brief frame rebuild if `notifyListeners()` triggers before `goBack()`.
  - `sample_data.dart` hardcodes `startDate: DateTime(2026, 12, 1)` (fine on `2026-12-22`, but hides sample doses on devices with clocks set before Dec 2026).

---

## 13. Dependencies and Configuration

### `pubspec.yaml` vs `pubspec.lock`
| Package | Declared Constraint | Locked Version | Category | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `go_router` | `^14.2.0` | `14.8.1` | Direct | Declarative routing & `ShellRoute` |
| `http` | `^1.6.0` | `1.6.0` | Direct | HTTP client for `ApiService` |
| `intl` | `^0.19.0` | `0.19.0` | Direct | Date/time formatting |
| `sqflite` | `^2.3.0` | `2.4.7` | Direct | Local SQLite database |
| `path` | `^1.9.0` | `1.9.1` | Direct | Safe cross-platform DB file path joining |
| `flutter_local_notifications` | `^22.3.3` | `22.3.3` | Direct | Scheduled OS notifications & action buttons |
| `timezone` | `^0.11.0` | `0.11.2` | Direct | Timezone-aware scheduling (`TZDateTime`) |
| `flutter_timezone` | `^5.1.0` | `5.1.1` | Direct | Reads device local IANA timezone |
| `flutter_lints` | `^4.0.0` | `4.0.0` | Dev | Recommended Dart/Flutter lint rules |
| `flutter_test` | SDK | SDK | Dev | Unit & widget testing framework |

### Configuration Files
- **`analysis_options.yaml`:** Includes `package:flutter_lints/flutter.yaml`; excludes `build/**` and `android/**`.
- **`android/app/build.gradle.kts`:** `namespace`/`applicationId = "com.example.medtime"`, Java 17 + `isCoreLibraryDesugaringEnabled = true` (`desugar_jdk_libs:2.1.4`), pinned `ndkVersion = "30.0.16248370"`, debug signing on release builds.
- **`android/app/src/main/AndroidManifest.xml`:** App label `"medtime"`, permissions (`INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`), receivers (`ActionBroadcastReceiver`, `ScheduledNotificationReceiver`, `ScheduledNotificationBootReceiver`).
- **Environment variables:** None used (`.env` not required).

---

## 14. Testing and Quality Assurance

### Automated Test Results
- **`flutter analyze`:** **0 issues found**
- **`flutter test`:** **13 / 13 passed** (`test/models_test.dart`: 12 unit tests; `test/widget_test.dart`: 1 widget smoke test).
  - *(Note: The widget test logs a caught `databaseFactory not initialized` message from `DueDosePopup` because headless widget tests do not initialize `sqflite_common_ffi`.)*

### Test Case Matrix

| ID | Feature | Test Scenario | Expected Result | Status |
| :--- | :--- | :--- | :--- | :--- |
| UT-01 | `Schedule` | Daily schedule across start/end bounds | Empty before start & after end; exact times inside | **Passed** (`models_test.dart`) |
| UT-02 | `Schedule` | Weekdays (`Mon`, `Fri`) | Fires Mon & Fri only; empty Tue | **Passed** (`models_test.dart`) |
| UT-03 | `Schedule` | `everyXDays` interval 3 | Fires day 1, empty day 2, fires day 4 | **Passed** (`models_test.dart`) |
| UT-04 | `Schedule` | `everyXHours` interval 8 from 08:00 | Day 1: 08:00, 16:00; Day 2: 00:00, 08:00, 16:00 | **Passed** (`models_test.dart`) |
| UT-05 | `Schedule` | `once` schedule | Fires on start date only | **Passed** (`models_test.dart`) |
| UT-06 | `dosesFor` | Unsorted meds + taken log | Sorted earliest first; log attached | **Passed** (`models_test.dart`) |
| UT-07 | `ProfileValidators` | Empty/short/valid name | Rejects empty & 1-char; accepts valid | **Passed** (`models_test.dart`) |
| UT-08 | `ProfileValidators` | Empty/invalid/valid email | Rejects invalid; accepts `name@domain.tld` | **Passed** (`models_test.dart`) |
| UT-09 | `ProfileValidators` | Optional phone | Accepts empty & valid formats; rejects `'123'` | **Passed** (`models_test.dart`) |
| UT-10 | `MedicineLabels` | Singular/plural/`ml` units | `'1 tablet'`, `'2 tablets'`, `'5 ml'` | **Passed** (`models_test.dart`) |
| UT-11 | `MedicineLabels` | 12-hour vs 24-hour formatting | `'06:05 PM'` vs `'18:05'`; `'Next: ...'` matches | **Passed** (`models_test.dart`) |
| UT-12 | `AppSettings` | `toJson()` / `fromJson()` round-trip | All booleans & strings preserved | **Passed** (`models_test.dart`) |
| WT-01 | App Navigation | Splash → Home → Profile → Edit Profile → Cancel → Settings (430×932) | All screens render with zero overflow | **Passed** (`widget_test.dart`) |
| MT-01 | SQLite CRUD | Add, edit, restart app, delete medicine | Edits keep dose logs; delete cascades logs | Manual test required |
| MT-02 | Notifications | Alarm fires & tap **Taken** while closed | Saves log in SQLite; UI updates on reopen | Manual test required |
| MT-03 | Settings Live | Toggle 24-hour & Sunday start, restart | Formats & History persist across restart | Manual test required |

---

## 15. Project Limitations and Future Improvements

### Current Limitations
- No **Skip** or **Undo** controls on `MedicineDetailsScreen` or `HistoryScreen`.
- No past-week/month calendar browsing in `HistoryScreen`.
- Home notification bell icon is static (hardcoded red dot, no action).
- `ProfileScreen` Help & support, About MedTime, and Log out are placeholders.
- `DueDosePopup` uses a separate database file (`medtime_popups.db`) and polls every 10 seconds.
- `ios/` folder is not generated; Android uses debug signing & `com.example.medtime`.
- Unused helper symbols remain in `lib/models/sample_data.dart` (`medicineById`, `sampleDoseLogs`).

### Recommended Future Improvements
1. **Dose Actions:** Add **Skip** and **Undo** buttons on `MedicineDetailsScreen` and `HistoryScreen`.
2. **History Calendar:** Wire the calendar icon and `"This month"` dropdown to browse arbitrary weeks/months.
3. **Consolidate Databases:** Move `shown` popups table into `medtime.db` (v4) and replace `medicine.id` parsing with an explicit `createdAt` column.
4. **Notification Refresh:** Trigger background rescheduling (e.g., WorkManager / daily renewal) for users who don't open the app for >30 days.
5. **Release Readiness:** Rename `applicationId`, capitalize `android:label="MedTime"`, unpin `ndkVersion` if needed, configure release keystore, and gate/remove `ApiPracticeScreen`.
6. **Platform Support:** Run `flutter create . --platforms=ios` if targeting iOS.
7. **Database Unit Tests:** Add `sqflite_common_ffi` dev dependency to test `DatabaseService` migrations and cascade deletes automatically.

---

## 16. Complete Execution Guide

### Prerequisites
- Flutter SDK `>=3.44.0` (verified on `3.47.3`)
- Dart SDK `>=3.13.0 <4.0.0` (bundled with Flutter)
- Android Studio / Android SDK + emulator or USB Android device (with Developer Options & USB Debugging enabled)
- VS Code (recommended) with Flutter & Dart extensions

### Setup & Run Commands (Windows PowerShell)
```powershell
# 1. Navigate to the project root
cd "c:\Users\WENSAM COMPUTERS DIK\Desktop\flutter code from html\medtime"

# 2. Verify Flutter & connected devices
flutter doctor
flutter devices

# 3. Install dependencies
flutter pub get

# 4. Run static analysis & automated tests
flutter analyze
flutter test

# 5. Run on connected device / emulator (full start required for DB v3 & notifications)
flutter run

# 6. Build release APK (currently signed with debug key)
flutter build apk --release
```

### Database Setup
No manual database setup is required. `medtime.db` (and `medtime_popups.db`) are created automatically on first launch inside the app's private SQLite directory, and `sampleMedicines` (4 demo medicines) are seeded automatically on fresh install.

### Common Troubleshooting
- **Profile or Settings fail to save after updating code:** Stop the app completely and run `flutter run` (hot reload skips `main()` and `onUpgrade()`).
- **NDK version error during Android build:** Install NDK `30.0.16248370` in Android Studio SDK Manager, or remove the hardcoded `ndkVersion` line in `android/app/build.gradle.kts`.
- **Notifications don't appear on Android 13+:** Grant **Notifications** and **Alarms & reminders** permissions in Android App Settings, and verify **Medicine reminders** is enabled inside MedTime **Settings**.

---

## 17. Important Code Explanation

| File / Symbol | What It Does | Why It Exists | Interactions | If Removed or Changed |
| :--- | :--- | :--- | :--- | :--- |
| `main()` (`lib/main.dart`) | Orchestrates startup init & wraps root app | Guarantees stores and notification IPC are ready before UI builds | `NotificationService`, all 3 stores, `appRouter`, `DueDosePopup` | App fails to launch or opens uninitialized without alarms |
| `Schedule.occurrencesOn()` (`lib/models/schedule.dart`) | Computes exact due timestamps for a calendar day | Single source of truth for schedule rules, DST-safe via UTC day diff | `Medicine.dosesOn()`, `dosesFor()`, `MedicineLabels.nextDose()` | Home, History, Details, Popups, and Notifications all break |
| `DatabaseService.saveMedicine()` (`lib/services/database_service.dart`) | Runs `UPDATE` before `INSERT` | Avoids `ConflictAlgorithm.replace` wiping `dose_logs` via cascade delete | `MedicineStore.save()`, `dose_logs` FK | Editing a medicine would silently erase its dose history |
| `NotificationService.reschedule()` + `_queue` | Cancels and re-adds up to 60 upcoming alarms sequentially | Prevents overlapping async calls from duplicating/dropping alarms | `MedicineStore`, `SettingsStore`, Android AlarmManager | Alarms duplicate, miss updates, or ignore Sound/Vibration settings |
| `onNotificationAction()` (`lib/services/notification_service.dart`) | Top-level `@pragma('vm:entry-point')` background handler | Logs **Taken** from the OS shade even when Flutter UI is dead | `DatabaseService`, `IsolateNameServer` | Background **Taken** button stops saving logs |
| `DueDosePopup` (`lib/widgets/due_dose_popup.dart`) | Global observer showing each missed dose once | Gives users a second chance to answer missed doses in-app | `MedicineStore`, `DatabaseService`, `medtime_popups.db`, `appRouter` | Missed doses only show in History without prompting |
| `appRouter` (`lib/router/app_router.dart`) | Maps URL paths to screens inside `ShellRoute` | Keeps bottom navigation persistent and supports deep-linkable `/medicines/:id` | All screens & `MainShell` | Navigation fails app-wide |

---

## 18. Final Technical Summary

- **Project Summary:** MedTime is a clean, offline-first Flutter medicine reminder application ported from an HTML prototype and upgraded into a fully functional local Android app.
- **Architecture Summary:** Layered singleton-store architecture (`ChangeNotifier` + `ListenableBuilder`) with `GoRouter` (`ShellRoute`) navigation, zero heavy state-management dependencies, and clean separation between `models`, `services`, `router`, `screens`, `widgets`, and `theme`.
- **Database Summary:** Local SQLite `medtime.db` (schema **v3**) with 4 tables (`medicines`, `dose_logs`, `profile`, `settings`), foreign-key cascade delete, self-healing `onOpen` table creation, plus `medtime_popups.db` (`shown`) for one-time missed-dose prompts.
- **Data Flow Summary:** User actions flow from screens → validation → `ChangeNotifier` stores → SQLite → `notifyListeners()` + serialized OS notification rescheduling; background notification **Taken** actions write directly to SQLite and ping the UI isolate via `IsolateNameServer`.
- **Main Achievements:** Full CRUD for medicines (preserving history on edits), 5 DST-safe schedule modes, live 12h/24h & Monday/Sunday settings, dynamic Android notification channels, profile editing with validation, `flutter analyze` clean (**0 issues**), and **13/13 passing tests**.
- **Current Status:** Ready for device testing and Git commit; recommended next milestones are **Skip / Undo doses**, **History calendar browsing**, consolidating `medtime_popups.db` into `medtime.db`, and Android release signing (`applicationId` + keystore).
