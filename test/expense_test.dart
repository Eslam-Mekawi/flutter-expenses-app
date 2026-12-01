import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_expenses_app/expense.dart';

void main() {
  test('formatMoney always shows two decimals', () {
    expect(formatMoney(42.5), '42.50');
    expect(formatMoney(7), '7.00');
  });

  test('totalOf adds all the amounts', () {
    final items = [
      Expense(title: 'Lunch', amount: 30, category: 'Food'),
      Expense(title: 'Bus', amount: 12.5, category: 'Transport'),
    ];
    expect(totalOf(items), 42.5);
  });

  test('isSameMonth checks the month and the year', () {
    final expense = Expense(
      title: 'Lunch',
      amount: 30,
      category: 'Food',
      date: DateTime(2026, 12, 1),
    );
    expect(expense.isSameMonth(DateTime(2026, 12, 25)), true);
    expect(expense.isSameMonth(DateTime(2026, 11, 30)), false);
    expect(expense.isSameMonth(DateTime(2025, 12, 1)), false);
  });

  test('an expense survives being saved and loaded', () {
    final expense = Expense(
      title: 'Lunch',
      amount: 30.5,
      category: 'Food',
      date: DateTime(2026, 12, 1),
    );
    final copy = Expense.fromJson(expense.toJson());
    expect(copy.title, 'Lunch');
    expect(copy.amount, 30.5);
    expect(copy.category, 'Food');
    expect(copy.date, DateTime(2026, 12, 1));
  });
}
