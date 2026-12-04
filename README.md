# flutter-expenses-app

A small daily expenses tracker built with Flutter and Dart.

## Features

- Add an expense with a title, amount, category and date
- See the total you spent this month at the top
- A monthly budget with a bar that turns red when you pass it
- Tap an expense to edit it (title, amount, category or date)
- Filter the list by category
- A summary screen (chart button at the top) shows how much each category took this month
- A "Last months" screen compares the money of the last six months with a bar for each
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
- `lib/history_page.dart`: the screen with the last six months
- `lib/budget.dart`: saving and loading the monthly budget
- `test/expense_test.dart`: unit tests for the model

## Status

Practice project, work in progress. Next ideas: a reminder to write the expenses every day, and a way to export them.
