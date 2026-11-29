# TinySpend

TinySpend is a simple mobile application developed using Flutter and Dart.

The app helps users keep track of small everyday purchases, organize them into categories, and view their overall spending. The goal is to make expense tracking quick and easy without complicated budgeting features.

## Main Features

- Add, view, edit, and delete purchases.
- Organize purchases into Food, Transport, and Other categories.
- View the total amount spent in QAR.
- Switch between All Purchases and Under QAR 20 tabs.
- Navigate between screens using Flutter navigation and a drawer.
- Display confirmation dialogs and save feedback.

## Technologies

**Flutter and Dart** for the user interface and navigation.

**SQLite** for local data storage through the Flutter `sqflite` package.

## Database Design

The database contains two tables, `categories` and `expenses`. Each expense references one category by its ID, and a category can contain multiple expenses. Amounts are stored as whole dirhams, so QAR 15.00 is stored as 1500.

## Project Status

TinySpend saves purchases locally on Android, iOS, and macOS. A new database starts with Coffee, Bus card, and Snack as examples. Edits and deletions remain saved after the app closes.

Run `flutter test` to check validation, SQLite persistence and constraints, and screen navigation. The SQLite implementation follows the [Flutter cookbook](https://docs.flutter.dev/cookbook/persistence/sqlite).

## UI Design

The application includes low-fidelity, high-fidelity, and interactive wireframes designed in Figma.

[View TinySpend on Figma](https://www.figma.com/design/krTYHRu4ER7HIXdCSuRgae)
