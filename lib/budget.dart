import 'package:shared_preferences/shared_preferences.dart';

/// Saves the monthly budget on the device.
///
/// The budget is one number, for example 3000, and it is used for every month.
/// 0 means that no budget is set.
class BudgetStorage {
  /// The name we use to find the number inside shared_preferences.
  static const String _key = 'monthlyBudget';

  /// The budget the user set. Returns 0 when nothing is saved yet.
  Future<double> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_key) ?? 0;
  }

  /// Saves the new budget. Sending 0 removes it.
  Future<void> save(double amount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_key, amount);
  }
}
