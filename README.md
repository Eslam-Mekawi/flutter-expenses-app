# flutter-expenses-app

A small daily expenses tracker built with Flutter and Dart.

## Features

- Add an expense with a title, amount, category and date
- See the total you spent this month at the top
- Filter the list by category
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
- `test/expense_test.dart`: unit tests for the model

## Status

Practice project, work in progress. Next ideas: edit an expense, a monthly report by category, and a simple chart.
