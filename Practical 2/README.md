# SafeHaven - Disaster Shelter Locator (SDG 11)

Flutter (Material 3) app. Practical 1 = UI prototype, **Practical 2 = local SQLite database (sqflite) with full CRUD**.
Device feature: **location** (geolocator). All shelters and accounts are stored in the database `safehaven.db` and survive an app restart.

> Runs on **Android / iOS** and also in **Chrome** (through `sqflite_common_ffi_web`).
>
> **Run in Chrome (no emulator needed):**
> ```bash
> flutter pub get
> dart run sqflite_common_ffi_web:setup     # copies sqlite3.wasm into web/ (needs internet)
> flutter run -d chrome --web-port 8080     # ALWAYS use the same port
> ```
> In Chrome the data is stored in the browser (IndexedDB) for `localhost:8080`. A different port or clearing
> browser data shows a fresh database.

## Run it

```bash
flutter create disaster_shelter_locator      # creates android/ ios/ web/ etc.
# copy this project's lib/, assets/ and pubspec.yaml over the new project
cd disaster_shelter_locator
flutter pub get
flutter run                                  # or: flutter run -d chrome
```

## Demo accounts (created the first time the app runs)

| Role | Email | Password | Can do |
|---|---|---|---|
| User | `user@shelter.com` | `user123` | Find and view shelters |
| Volunteer | `volunteer@shelter.com` | `volunteer123` | Add shelters, and edit / delete only the shelters they added (the 6 sample shelters belong to this account) |

Passwords are now checked against the database (stored as a salted SHA-256 hash, never as plain text).

To register as a **Volunteer**, choose "Volunteer" on the Register screen and enter a valid
**Volunteer ID code** from the `volunteer_codes` table: `SH-VOL-2026`, `SH-VOL-2027`
(`SH-ADM-2026` / `SH-ADM-2027` from Practical 1 also work).

## Database (Practical 2)

- Package: `sqflite` (+ `path`, `crypto`). File: `safehaven.db` in the app's databases folder.
- Tables: `users`, `shelters` (`created_by` -> `users.id`, foreign key), `volunteer_codes`.
- **All SQL is in `lib/database/database_helper.dart`.** Screens never write SQL.
- CRUD methods: `createShelter`, `readShelters` / `readShelterById`, `updateShelter`, `deleteShelter`.
- Every query uses `?` placeholders (`where: 'id = ?', whereArgs: [id]`).
- To reset the data: uninstall the app (or Android: Settings > Apps > SafeHaven > Storage > Clear data).

## Location permissions (required, otherwise GPS will always fail)

**Android** - `android/app/src/main/AndroidManifest.xml`, inside `<manifest>` and above `<application>`:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

**iOS** - `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We use your location to show the nearest disaster shelters.</string>
```

**Get directions** opens Google Maps (url_launcher). On Android 11+ add this inside `<manifest>` of AndroidManifest.xml if the map does not open:

```xml
<queries>
  <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
</queries>
```

**Emulator tip:** Android emulator > "..." > Location, set a point, then press the refresh icon in the app.
If permission is denied or GPS is off, the app falls back to central Kuala Lumpur.

## Screens
1. Onboarding (3 pages)  2. Login  3. Register (User / Volunteer + volunteer ID code)
4. Dashboard (BottomNavigationBar: Home, Shelters, Profile)  5. Shelter list (main feature)
6. Shelter details (Get directions opens Google Maps)  7. Add / Edit / Delete shelter form (Volunteer only)

**Profile tab:** Edit profile and Change password (show a "coming in a later practical" message),
Emergency numbers (User) or Shelters added (Volunteer), About SafeHaven (includes SDG 11), Log out.

**Volunteer extras:** Add shelter button, "My shelters" filter, quick edit icon on their own shelters.

## Folder layout
```
lib/main.dart                      app + routes
lib/theme/app_theme.dart           the ONE ThemeData (navy + red) + card decoration
lib/database/database_helper.dart  the database agent: CREATE TABLEs + every query (CRUD)
lib/database/seed_data.dart        first-run data inserted once into the database
lib/models/shelter.dart            Shelter model with toMap() / fromMap()
lib/models/app_user.dart           AppUser model with toMap() / fromMap()
lib/services/shelter_store.dart    location logic + calls DatabaseHelper, tells screens to reload
lib/services/session.dart          logged-in user, roles, login / register through the database
lib/services/password_hasher.dart  salted SHA-256 password hashing
lib/widgets/shelter_loader.dart    FutureBuilder with loading / error / empty / data states
lib/widgets/                       shelter card + type icons, logo, bottom wave
lib/screens/*.dart                 the screens
test/models_test.dart              toMap / fromMap round-trip tests
assets/images/                     logo and onboarding illustrations
```

Sample shelter names and coordinates are illustrative only.
