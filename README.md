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

**SQLite** for local data storage, planned for the database integration phase.

## Database Design

The database will contain two tables, `categories` and `expenses`, with a one-to-many relationship. Each expense belongs to one category, while a category can contain multiple expenses.

## Project Status

Currently working on the Flutter frontend, recreating the approved Figma wireframes and implementing screen navigation. Database integration will be completed in a later milestone.

## UI Design

The application includes low-fidelity, high-fidelity, and interactive wireframes designed in Figma.

[View TinySpend on Figma](https://www.figma.com/design/krTYHRu4ER7HIXdCSuRgae)
