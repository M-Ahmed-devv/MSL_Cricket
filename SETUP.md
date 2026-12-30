# MSL Cricket setup

The app currently runs in local mode. Teams and match records are stored on
the device using `shared_preferences`; no Firebase project is needed.

From the project root, run:

    flutter pub get
    flutter run

The `firestore.rules` file is included for a future Firebase-backed setup and
is not used by the current local-mode app.
