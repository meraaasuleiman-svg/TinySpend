TinySpend
INFS4104 Mobile App Technologies

TinySpend tracks everyday purchases in QAR. It stores purchases on the
device using SQLite.

Requirements

- A Flutter SDK that includes Dart 3.13.4 or newer within Dart 3.
- An Android emulator or device, an iOS simulator or device, or a macOS
  desktop target. For iOS development, use a Mac with Xcode installed.
- Internet access for the first dependency installation.

Setup and run

1. Open the project folder that contains pubspec.yaml in a terminal.
   If you received just the submitted source files, use the complete
   Flutter project at https://github.com/meraaasuleiman-svg/TinySpend
   for the platform folders. Keep the submitted lib/ directory and
   pubspec.yaml together in the project root. Keep pubspec.lock there
   as well if it was included.
2. Download the dependencies listed in pubspec.yaml.

   flutter pub get

3. Start an emulator or simulator, or connect a physical device.
   To see the available targets, run the following command.

   flutter devices

4. Start TinySpend. If Flutter lists more than one device, select an
   Android, iOS, or macOS target.

   flutter run

   To run directly on a Mac desktop, use flutter run -d macos.

Packages and database

The sqflite and path packages are already declared in pubspec.yaml.
The sqflite_common_ffi package is used by the automated database tests.
No separate database installation, data file, or custom asset folder
is needed. TinySpend creates the database on the device on first launch.

The database is initialized with the Food, Transport, and Other
categories and three example purchases. Add, edit, and delete changes
are saved locally and remain after restarting the app.

Verification

If the full project with the test/ directory is available, run
flutter test from the project root after installing dependencies.
