# Bluewell — Flutter front-end

CSS3344 Mobile Application Development | Group 16 | Health & Wellness App

**Status:** Initial Flutter source implementation, awaiting Flutter SDK build, automated test execution and Android visual review. This is a front-end demo, not a production health application or a compiled APK.

This source package follows the 22-page `Untitled.pdf` export supplied by the group (17 screens and 5 pop-up designs). It uses ordinary Flutter widgets, Dart, shared styling and one reactive `ChangeNotifier` view model. No third-party packages, real health readings, backend accounts or server services are required for the demo.

## 1. Set up Flutter on your computer

Install the current stable Flutter SDK (minimum Flutter 3.35 / Dart 3.9), Visual Studio Code with the Flutter extension, and Android Studio with the Android SDK and an emulator. Follow the official installation guide: https://docs.flutter.dev/get-started/install

Open a terminal and run:

```text
flutter --version
flutter doctor
```

Resolve Android toolchain errors, including licenses if Flutter Doctor asks for them (`flutter doctor --android-licenses`). Launch an Android virtual device in Android Studio's Device Manager, or connect an Android phone with USB debugging enabled.

## 2. Create the Android project from this source package

The archive contains the authored `lib/`, `test/` and configuration files. It deliberately does not include generated Android Gradle files because the Flutter SDK was unavailable in the authoring environment. The setup scripts generate the correct native wrapper using **your installed Flutter version**. They create a new sibling directory named `bluewell`, refuse an existing destination, and copy in the authored code. The project identifier `com.group16.bluewell` is provisional; confirm it with your group before publishing.

### Windows (PowerShell)

Extract the zip, open the `Bluewell_Frontend` folder in File Explorer, and open a PowerShell terminal in that folder. Run:

```powershell
.\setup.ps1
```

If script execution is blocked, inspect the script and use the manual instructions below rather than changing system-wide execution policies. For another folder: `./setup.ps1 -Destination C:\Projects\bluewell`.

### macOS / Linux (bash)

```bash
bash setup.sh
```

### Manual setup (if the script is unavailable)

From a folder that does not already contain a `bluewell` directory:

```text
flutter create --platforms=android --org com.group16 --project-name bluewell bluewell
```

Copy the supplied `lib/` and `test/` contents into the newly generated `bluewell/` project, replacing the generated `lib/main.dart`. Remove ONLY the generated `test/widget_test.dart` (it tests the template counter app, not Bluewell). Copy the supplied `pubspec.yaml`, `analysis_options.yaml`, `README.md`, `SCREEN_INVENTORY.md`, `BACKEND_HANDOVER.md`, and `VERIFICATION.md` into the generated project. Merge the supplied `.gitignore` entries into the generated `.gitignore`. In `android/app/src/main/AndroidManifest.xml`, change the application label from `bluewell` to `Bluewell` if desired.

Then, from the generated project root:

```text
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter devices
flutter run
```

Open **the generated `bluewell` folder**, not the source overlay folder, in VS Code. If analysis or tests report errors, stop and retain the exact output before proceeding. The package has not been executed on a device yet.

## 3. Try the demo

- Login: enter `demo@example.com` and `demo1234`. Any syntactically valid email and password of 8+ characters are accepted locally. **Do not use a real password or actual health information.** No account is created or checked.
- Tap Continue to Today. Explore the five tabs: Today, Water, Meals, Progress, Profile.
- Add 250 mL in Water. The initial 1.25 L should become 1.50 L in Hydration, Today and the Progress chart. Edit a goal or enter a custom amount.
- Open Meals → Log a meal. Use the sample-fill action or enter a fictional meal; the total should update in the dashboard. Camera/library are labelled attachment simulations.
- From Today, open View activity, Explore nearby places, Reminders or Sync & offline. The map, sensors, notification preview and connection state are simulated.
- In Profile, edit a goal, change optional details, choose a gender preference, or manage the sample connected device. Choose Woman to show Cycle tracking, following the Figma reference. Open the calendar and log a sample period date. Estimates are fictional and not medical guidance.
- In Sync & offline, simulate offline, add water or a meal, and check the pending count. Reconnect to clear the simulated count. No real data is transmitted. Log out to clear the demo session.
- Try sign up → personal details → Finish setup (or Skip for now) separately.

The reference uses Thursday, December 3, 2026 as its demo date. This is intentional. Steps, watch readings, places, prior trends and period estimates are fictional. All edits are held in memory only; logout or restarting the application resets them. The visual style is an approximation of the Figma export: Android's default Roboto and Material icons, adaptive layouts and native system bars rather than copying the exported iOS-style status bar. No Figma source was modified.

## 4. Where to edit the code

```text
lib/
  main.dart                       App shell, page selection, shared bottom tabs
  model/
    wellness_view_model.dart      Typed demo records, shared state and actions
  ui/
    design.dart                   Colours, cards, buttons, inputs, icons, theme
    auth.dart                     Login, sign-up, personal details, welcome
    tracking.dart                 Today, Water, Meals, Log meal, Progress
    secondary.dart                Activity, Nearby, Reminders, Profile,
                                  Gender, Cycle, Log period, Sync & offline
 test/
    view_model_test.dart          State and validation tests
    app_test.dart                 Navigation, hydration and responsive smoke tests
```

The data flow is **View → ViewModel → change notification → View rebuild**. The UI does not make HTTP requests. See `BACKEND_HANDOVER.md` for implementation boundaries and suggested interfaces. See `SCREEN_INVENTORY.md` for a source-to-screen map and `VERIFICATION.md` for validation status and the remaining checks.

## 5. APK and GitHub

After the app passes analysis, tests and Android manual review, create a debug APK for testing:

```text
flutter build apk --debug
```

Typical output: `build/app/outputs/flutter-apk/app-debug.apk`. For the final assignment, coordinate production configuration and signing with your group before producing a release APK. Do not commit signing keys, credentials, real health information, Gradle caches or generated build output.

The original repository is https://github.com/SampanSoupMan/MAD-Assignment-G16 . At handover it was empty and available read-only to the connected accounts. **No commit or push has been performed.** Ask its owner to grant contributor access and agree on the repository's structure (Flutter app plus separate Web Admin). Commit the generated app and reviewed source to an agreed branch; do not replace any work your teammates add.

Flutter CLI reference: https://docs.flutter.dev/reference/flutter-cli
