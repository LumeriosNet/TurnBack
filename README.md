<img src="docs/logo.png" width="96" alt="TurnBack logo">

# TurnBack

Safety companion for people who hike, cycle or ride a motorbike **alone**.

You tell TurnBack when you will be back. During the trip it computes whether you still
have time to return (**Return Clock**) and warns you when you must turn around. If you
do not check in after the deadline and a grace period, it sends your last known position
to an emergency contact (**dead man's switch**).

Course project - CO3043 Mobile Application Development, HCMUT (semester 261).
Author: Louis MOREL (2660035). Instructor: Dr. Phan Tran Minh Khue.

| Protected | Turn back | Grace period | Alert sent |
|---|---|---|---|
| ![](docs/screenshots/cockpit-active.png) | ![](docs/screenshots/cockpit-warning.png) | ![](docs/screenshots/cockpit-grace.png) | ![](docs/screenshots/cockpit-alert.png) |

## Deliverables

| Document | File |
|---|---|
| Assignment 01 - Specification | [docs/A01-Specification.pdf](docs/A01-Specification.pdf) |
| Assignment 02 - Implementation report (completeness, change log, test report) | [docs/A02-Implementation-Report.pdf](docs/A02-Implementation-Report.pdf) |
| Source of both documents | [docs/tools/](docs/tools/) (`python3 docs/tools/build_docs.py`) |

## Build and run

Requirements: Flutter 3.50 (stable channel) with Dart 3.14, Android SDK 36, JDK 17 or later,
an Android phone or emulator running Android 7.0 (API 24) or later.
No account, API key or configuration file is needed.

```bash
git clone https://github.com/LumeriosNet/TurnBack.git
cd TurnBack
flutter pub get
flutter analyze              # no issue expected
flutter test                 # 36 tests
flutter run                  # debug build on the connected device
flutter build apk --release  # build/app/outputs/flutter-apk/app-release.apk
```

Install a built APK with `flutter install` or `adb install build/app/outputs/flutter-apk/app-release.apk`.

Troubleshooting:

- `flutter doctor` must show a green Android toolchain. A JRE without `javac` is not enough:
  install a JDK and point Flutter to it with `flutter config --jdk-dir <path>`.
- The first Gradle build downloads the NDK and CMake (about 10 minutes on a slow connection).

## Try it in 90 seconds (demo mode)

1. **Settings** - turn **Demo mode** on (time runs 60x faster, GPS is simulated, alerts are real).
2. **Contacts** - add a contact; keep the generated channel name. Use the menu > *Copy subscription
   link* and open that link in a browser: this is what the contact sees.
3. **Protection** - Motorbike, **+1 h**, **START PROTECTION**.
4. About 26 s: amber **TURN BACK NOW**. 60 s: red **CHECK IN NOW** with an alarm.
   75 s: **ALERT SENT** - the browser shows the alert with a map link.
5. **I AM SAFE** sends an all-clear. The session is in **History**.

For real use, turn demo mode off and allow the location permission when you start a session.

## How alerts reach the contact

TurnBack has no backend. Alerts are published to an [ntfy](https://ntfy.sh) channel over HTTPS;
the contact subscribes to that channel in a browser or in the ntfy app. The channel name is random
and acts as a shared secret: share it privately. A self-hosted ntfy server can be set in Settings.

## Architecture

```
lib/
  domain/        pure Dart: entities, Return Clock, state machine, outbox logic, ports (interfaces)
  data/          SQLite repositories, ntfy HTTP gateway, GPS, clocks, alarm sound
  presentation/  SessionController (ViewModel), composition root, screens
test/            unit tests with in-memory fakes
```

Layered MVVM with `ChangeNotifier`. The domain depends on nothing; the data layer implements the
domain's ports; demo mode is just another clock and another location source. See the specification,
section 4.

## Known limitations

- **Keep the app on screen** during a session: this version does not track in the background
  (requirement FR-17, not delivered).
- **The alert is sent by the phone.** If the phone is destroyed or never gets network again, no
  alert leaves (requirement FR-18, not delivered). Alerts are queued and retried while offline.
- The Return Clock uses straight-line distance with a detour factor: a decision aid, not navigation.
- Android only. Not a certified emergency device.

The reasons are discussed in the change log of the implementation report.

## Use of AI tools

**The design is the author's; the implementation was delegated to an AI assistant.**

- *Author*: the concept and its two mechanisms (Return Clock, dead man's switch), the persona, the
  visual identity and the feature priorities, presented in class on 13 November 2026 before any code
  existed; then scope decisions, design trade-offs, testing on his own phone and review.
- *AI assistant (Claude Code, Anthropic)*: the Dart code, the unit tests, the diagrams and the first
  draft of the documents, under the author's direction.

Commits written with the assistant carry a `Co-Authored-By` trailer.
