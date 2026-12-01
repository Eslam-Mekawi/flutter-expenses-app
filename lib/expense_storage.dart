import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'expense.dart';

/// Saves and loads the expenses on the device.
///
/// shared_preferences can only store small pieces of text, so we turn the
/// list of expenses into JSON text before saving it, and turn it back
/// into a list when the app starts.
class ExpenseStorage {
  /// The name we use to find our text inside shared_preferences.
  static const String _key = 'expenses';

  /// Loads the saved expenses. Returns an empty list if nothing is saved yet.
  Future<List<Expense>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => Expense.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Saves the whole list of expenses, replacing what was saved before.
  Future<void> save(List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(expenses.map((e) => e.toJson()).toList());
    await prefs.setString(_key, text);
  }
}
