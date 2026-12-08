import 'package:material_ui/material_ui.dart';

import 'budget.dart';
import 'expense.dart';
import 'expense_storage.dart';
import 'history_page.dart';
import 'summary_page.dart';

void main() {
  runApp(const ExpensesApp());
}

/// The root of the app: it sets the colors and opens the expenses screen.
class ExpensesApp extends StatelessWidget {
  const ExpensesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Expenses',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ExpensesPage(),
    );
  }
}

/// The main screen: a total for this month, a category filter and the list.
class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  final ExpenseStorage _storage = ExpenseStorage();

  /// Handles saving and loading the monthly budget.
  final BudgetStorage _budgetStorage = BudgetStorage();

  /// The budget for one month. 0 means no budget is set.
  double _budget = 0;

  /// All the expenses, as they are saved on the device.
  final List<Expense> _expenses = [];

  /// The chosen category. null means "All".
  String? _filter;

  /// true while we are still loading the saved expenses.
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Reads the saved expenses when the screen opens.
  Future<void> _load() async {
    final saved = await _storage.load();
    final budget = await _budgetStorage.load();
    setState(() {
      _expenses
        ..clear()
        ..addAll(saved);
      _budget = budget;
      _loading = false;
    });
  }

  /// Saves the list after every change.
  Future<void> _save() async {
    await _storage.save(_expenses);
  }

  /// Asks for the monthly budget and saves it.
  /// An empty answer or 0 removes the budget.
  Future<void> _editBudget() async {
    final controller = TextEditingController(
      text: _budget == 0 ? '' : formatMoney(_budget),
    );
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Monthly budget'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Amount',
            suffixText: currency,
            hintText: '0 removes the budget',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == null) return;
    final value = double.tryParse(result.trim()) ?? 0;
    setState(() => _budget = value < 0 ? 0 : value);
    await _budgetStorage.save(_budget);
  }

  /// The expenses we show now: filtered by category, newest first.
  List<Expense> get _visible {
    final list = _filter == null
        ? List<Expense>.of(_expenses)
        : _expenses.where((e) => e.category == _filter).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// The total of the visible expenses that were spent this month.
  double get _monthTotal => totalOf(expensesInMonth(_visible, DateTime.now()));

  /// Opens the small form to add a new expense, or to change one
  /// when [index] is given.
  Future<void> _showEditor({int? index}) async {
    final result = await showDialog<Expense>(
      context: context,
      builder: (context) => AddExpenseDialog(
        expense: index == null ? null : _expenses[index],
      ),
    );
    if (result == null) return;
    setState(() {
      if (index == null) {
        _expenses.add(result); // a new expense
      } else {
        _expenses[index] = result; // replace the old values
      }
    });
    await _save();
  }

  /// Removes one expense and shows an Undo button for a few seconds.
  void _delete(Expense expense) {
    final index = _expenses.indexOf(expense);
    setState(() => _expenses.remove(expense));
    _save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${expense.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _expenses.insert(index, expense));
            _save();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Expenses'),
        actions: [
          // Opens the screen that adds up this month by category.
          IconButton(
            icon: const Icon(Icons.pie_chart),
            tooltip: 'This month',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SummaryPage(expenses: _expenses),
                ),
              );
            },
          ),
          // Opens the screen with the last six months.
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Last months',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => HistoryPage(expenses: _expenses),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildTotalCard(visible),
                _buildFilterRow(),
                Expanded(child: _buildList(visible)),
              ],
            ),
    );
  }

  /// The card at the top: this month's total, and the budget under it.
  Widget _buildTotalCard(List<Expense> visible) {
    final theme = Theme.of(context);
    final spent = _monthTotal;
    final over = _budget > 0 && spent > _budget;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Card(
        elevation: 0,
        color: theme.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Both halves can shrink, so the money and the count always
              // fit next to each other, even on a narrow screen.
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('This month', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 4),
                        Text(
                          '${formatMoney(spent)} $currency',
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${visible.length} items',
                            style: theme.textTheme.labelLarge,
                            textAlign: TextAlign.end),
                        const SizedBox(height: 4),
                        Text(_filter ?? 'All categories',
                            style: theme.textTheme.labelMedium,
                            textAlign: TextAlign.end),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_budget > 0) ...[
                // How much of the budget is already spent.
                LinearProgressIndicator(
                  value: (spent / _budget).clamp(0.0, 1.0),
                  minHeight: 8,
                  color: over ? Colors.red : null,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        over
                            ? 'Over the budget by ${formatMoney(spent - _budget)} $currency'
                            : '${formatMoney(spent)} of ${formatMoney(_budget)} $currency',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: _editBudget,
                      child: const Text('Change'),
                    ),
                  ],
                ),
              ] else
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _editBudget,
                    icon: const Icon(Icons.savings, size: 18),
                    label: const Text('Set a monthly budget'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// A row of buttons to choose a category, or All.
  /// The chips wrap onto a second line on a narrow screen, so the last one is
  /// never cut off at the right edge.
  Widget _buildFilterRow() {
    final options = <String?>[null, ...categories];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in options)
            ChoiceChip(
              label: Text(option ?? 'All'),
              selected: _filter == option,
              onSelected: (_) => setState(() => _filter = option),
            ),
        ],
      ),
    );
  }

  /// The list of expenses, or a short message when there is nothing to show.
  Widget _buildList(List<Expense> visible) {
    if (visible.isEmpty) return _buildEmpty();
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
      itemCount: visible.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final expense = visible[index];
        return Dismissible(
          key: ObjectKey(expense),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => _delete(expense),
          child: Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              // Tapping a row opens the same form with the old values.
              onTap: () => _showEditor(index: _expenses.indexOf(expense)),
              leading: CircleAvatar(child: Text(_emojiFor(expense.category))),
              title: Text(expense.title),
              subtitle:
                  Text('${expense.category} - ${formatDate(expense.date)}'),
              trailing: Text(
                '${formatMoney(expense.amount)} $currency',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        );
      },
    );
  }

  /// The screen we show when the list is empty.
  Widget _buildEmpty() {
    // The bottom padding keeps the hint clear of the Add button.
    return Padding(
      padding: const EdgeInsets.only(bottom: 88),
      child: Center(
        // Scrollable, so the message still fits on a short screen.
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long, size: 56, color: Colors.grey),
              const SizedBox(height: 12),
              Text('No expenses here yet',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              const Text('Tap "Add expense" to add the first one.'),
            ],
          ),
        ),
      ),
    );
  }

  /// A small picture for each category, so the list is easy to read.
  String _emojiFor(String category) {
    switch (category) {
      case 'Food':
        return '🍔';
      case 'Transport':
        return '🚌';
      case 'Home':
        return '🏠';
      case 'Health':
        return '💊';
      case 'Fun':
        return '🎮';
      default:
        return '📦';
    }
  }
}

/// The small form we show to add a new expense, or to change one.
class AddExpenseDialog extends StatefulWidget {
  const AddExpenseDialog({super.key, this.expense});

  /// When this is not null, the form starts with the old values
  /// and we save the changes to that expense.
  final Expense? expense;

  @override
  State<AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<AddExpenseDialog> {
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late String _category;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    // Empty for a new expense, or the old values when we edit one.
    final old = widget.expense;
    _title = TextEditingController(text: old?.title ?? '');
    _amount = TextEditingController(
      text: old == null ? '' : formatMoney(old.amount),
    );
    _category = old?.category ?? categories.first;
    _date = old?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// Opens the calendar so the user can pick another day.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  /// Checks the two text fields, then closes the form and returns the expense.
  void _submit() {
    final title = _title.text.trim();
    final amount = double.tryParse(_amount.text.trim());
    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write a title and an amount bigger than 0')),
      );
      return;
    }
    Navigator.pop(
      context,
      Expense(
        title: title,
        amount: amount,
        category: _category,
        date: _date,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.expense == null ? 'New expense' : 'Edit expense'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Lunch',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount',
                suffixText: currency,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Date:'),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(formatDate(_date)),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.expense == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
