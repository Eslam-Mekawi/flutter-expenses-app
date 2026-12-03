# flutter-expenses-app

A small daily expenses tracker built with Flutter and Dart.

## Features

- Add an expense with a title, amount, category and date
- See the total you spent this month at the top
- Tap an expense to edit it (title, amount, category or date)
- Filter the list by category
- A summary screen (chart button at the top) shows how much each category took this month
- Swipe an expense to the left to delete it, with an Undo button
- Expenses are saved on the device (shared_preferences)

## Run it

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. In this folder, run `flutter create .` once to generate the platform folders (android, ios, and so on). It keeps the existing `lib/main.dart` and `pubspec.yaml`.
3. Run `flutter pub get`
4. Run `flutter run`

## Project layout

- `lib/main.dart`: the screen, the list and the add form
- `lib/expense.dart`: the Expense model and small helpers (money and date text)
- `lib/expense_storage.dart`: saving and loading the expenses on the device
- `lib/summary_page.dart`: the screen that adds up this month by category
- `test/expense_test.dart`: unit tests for the model

## Status

Practice project, work in progress. Next ideas: a monthly budget with a warning when it is close, and a simple chart of the last months.
