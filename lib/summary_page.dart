import 'package:material_ui/material_ui.dart';

import 'expense.dart';

/// A screen that shows how much money went to each category this month.
class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key, required this.expenses});

  /// All the expenses of the app. We only look at this month.
  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final thisMonth = expensesInMonth(expenses, now);
    final total = totalOf(thisMonth);

    // Add up the money of each category.
    final totals = totalsByCategory(thisMonth);

    // Show the biggest category first.
    final sorted = categories.toList()
      ..sort((a, b) => totals[b]!.compareTo(totals[a]!));

    return Scaffold(
      appBar: AppBar(title: Text(monthName(now))),
      body: thisMonth.isEmpty
          ? const Center(child: Text('No expenses this month yet.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Total: ${formatMoney(total)} $currency',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${thisMonth.length} expenses'),
                const SizedBox(height: 20),
                for (final category in sorted)
                  if ((totals[category] ?? 0) > 0)
                    _CategoryRow(
                      category: category,
                      amount: totals[category]!,
                      total: total,
                    ),
              ],
            ),
    );
  }
}

/// One line of the summary: the category name, the money and a small bar.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.total,
  });

  /// The category name, for example "Food".
  final String category;

  /// How much money went to this category this month.
  final double amount;

  /// The total of the month, used to work out the length of the bar.
  final double total;

  @override
  Widget build(BuildContext context) {
    // 0.0 means nothing and 1.0 means all the money of the month.
    final share = total == 0 ? 0.0 : amount / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(category),
              Text('${formatMoney(amount)} $currency'),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: share, minHeight: 8),
          ),
        ],
      ),
    );
  }
}
