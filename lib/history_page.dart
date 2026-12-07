import 'package:material_ui/material_ui.dart';

import 'expense.dart';

/// A screen with the money spent in the last months, so the months can be
/// compared with each other.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.expenses});

  /// All the expenses of the app.
  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final months = lastMonths(expenses, DateTime.now(), 6);

    // The biggest month, so every bar is drawn at a good size.
    var biggest = 0.0;
    for (final month in months) {
      if (month.total > biggest) biggest = month.total;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Last months')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final month in months)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(monthName(month.month),
                          style: theme.textTheme.titleSmall),
                      Text('${formatMoney(month.total)} $currency'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // The bar grows in when the screen opens.
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: 0,
                      end: biggest == 0 ? 0 : month.total / biggest,
                    ),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(value: value, minHeight: 8),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
