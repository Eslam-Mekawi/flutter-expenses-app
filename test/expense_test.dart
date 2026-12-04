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

  test('expensesInMonth keeps only the chosen month', () {
    final items = [
      Expense(
          title: 'Lunch',
          amount: 30,
          category: 'Food',
          date: DateTime(2026, 12, 1)),
      Expense(
          title: 'Bus',
          amount: 10,
          category: 'Transport',
          date: DateTime(2026, 11, 30)),
    ];
    final december = expensesInMonth(items, DateTime(2026, 12, 15));
    expect(december.length, 1);
    expect(december.first.title, 'Lunch');
  });

  test('totalsByCategory adds the money of each category', () {
    final items = [
      Expense(title: 'Lunch', amount: 30, category: 'Food'),
      Expense(title: 'Dinner', amount: 20, category: 'Food'),
      Expense(title: 'Bus', amount: 10, category: 'Transport'),
    ];
    final totals = totalsByCategory(items);
    expect(totals['Food'], 50);
    expect(totals['Transport'], 10);
    expect(totals['Health'], 0); // a category with no expenses stays at 0
  });

  test('monthName writes the month and the year', () {
    expect(monthName(DateTime(2026, 12, 1)), 'December 2026');
  });

  test('lastMonths gives the newest month first and keeps the empty ones', () {
    final items = [
      Expense(
          title: 'Lunch',
          amount: 30,
          category: 'Food',
          date: DateTime(2026, 12, 2)),
      Expense(
          title: 'Bus',
          amount: 10,
          category: 'Transport',
          date: DateTime(2026, 10, 5)),
    ];
    final months = lastMonths(items, DateTime(2026, 12, 15), 3);
    expect(months.length, 3);
    expect(months.first.total, 30);
    expect(months[1].total, 0); // November had no expenses
    expect(months.last.total, 10);
  });
}
