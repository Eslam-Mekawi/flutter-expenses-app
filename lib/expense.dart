/// The Expense model: one record of money you spent.
///
/// A model is a small class that describes the data of the app.
/// Here, one expense has a title, an amount, a category and a date.
class Expense {
  Expense({
    required this.title,
    required this.amount,
    required this.category,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  /// What the money was for, for example "Lunch".
  String title;

  /// How much was spent.
  double amount;

  /// The category name, for example "Food".
  String category;

  /// The day the money was spent. If we do not pass one, we use today.
  DateTime date;

  /// true when this expense was in the same month and year as [other].
  bool isSameMonth(DateTime other) {
    return date.year == other.year && date.month == other.month;
  }

  /// Turns the expense into a Map so it can be saved as text (JSON).
  Map<String, dynamic> toJson() => {
        'title': title,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
      };

  /// Builds an expense back from a Map that was loaded from saved text.
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }
}

/// The categories the app offers.
const List<String> categories = [
  'Food',
  'Transport',
  'Home',
  'Health',
  'Fun',
  'Other',
];

/// The money name used in the app. Change it if you use another currency.
const String currency = 'EGP';

/// Writes an amount with two decimals, for example 42.5 becomes "42.50".
String formatMoney(double amount) => amount.toStringAsFixed(2);

/// Adds up the amounts of a list of expenses.
double totalOf(List<Expense> expenses) {
  double sum = 0;
  for (final expense in expenses) {
    sum += expense.amount;
  }
  return sum;
}

/// Writes a date as year-month-day, for example 2026-12-01.
String formatDate(DateTime d) {
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$day';
}

/// The name of the month, for example "December 2026".
String monthName(DateTime d) {
  const names = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${names[d.month - 1]} ${d.year}';
}

/// The expenses that were spent in the same month as [month].
List<Expense> expensesInMonth(List<Expense> list, DateTime month) {
  return list.where((e) => e.isSameMonth(month)).toList();
}

/// Adds up the money of each category for the expenses in [list].
/// Every category starts at 0, so the result always has all of them.
Map<String, double> totalsByCategory(List<Expense> list) {
  final result = <String, double>{};
  for (final category in categories) {
    result[category] = 0;
  }
  for (final expense in list) {
    result[expense.category] = (result[expense.category] ?? 0) + expense.amount;
  }
  return result;
}

/// One month and the money that was spent in it.
class MonthTotal {
  MonthTotal({required this.month, required this.total});

  /// The first day of the month.
  final DateTime month;

  /// The money spent in that month.
  final double total;
}

/// The money of the last [count] months, the newest month first.
/// A month without expenses comes back with a total of 0.
List<MonthTotal> lastMonths(List<Expense> list, DateTime now, int count) {
  final result = <MonthTotal>[];
  for (var i = 0; i < count; i++) {
    // DateTime also goes to the year before when the month is 0 or less.
    final month = DateTime(now.year, now.month - i, 1);
    result.add(MonthTotal(
      month: month,
      total: totalOf(expensesInMonth(list, month)),
    ));
  }
  return result;
}
