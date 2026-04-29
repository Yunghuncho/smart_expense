import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../models/expense_model.dart';
import '../models/budget_model.dart';
import '../configs/app_config.dart';

class ExpenseController extends GetxController {
  final RxList<ExpenseModel> expenses = <ExpenseModel>[].obs;
  final RxList<BudgetModel> budgets = <BudgetModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString filterType = 'all'.obs;
  final RxString currentMonth = ''.obs;
  final RxList<Map<String, dynamic>> budgetProgress =
      <Map<String, dynamic>>[].obs;

  final int userId;

  ExpenseController({required this.userId});

  // Computed properties
  double get totalIncome => expenses
      .where((e) => e.type == 'income')
      .fold(0, (sum, e) => sum + e.amount);

  double get totalExpense => expenses
      .where((e) => e.type == 'expense')
      .fold(0, (sum, e) => sum + e.amount);

  double get balance => totalIncome - totalExpense;

  List<ExpenseModel> get filtered {
    if (filterType.value == 'income') {
      return expenses.where((e) => e.type == 'income').toList();
    }
    if (filterType.value == 'expense') {
      return expenses.where((e) => e.type == 'expense').toList();
    }
    return expenses;
  }

  List<ExpenseModel> get recentFive {
    final sorted = expenses.toList()..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  Map<String, double> get expenseByCategory {
    final map = <String, double>{};
    for (final e in expenses.where((e) => e.type == 'expense')) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    currentMonth.value = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    refreshAll();
  }

  // Update budget progress whenever expenses or budgets change
  void _updateBudgetProgress() {
    budgetProgress.value = budgets.map((b) {
      final spent = expenseByCategory[b.category] ?? 0;
      final pct = b.amount > 0 ? (spent / b.amount).clamp(0.0, 1.0) : 0.0;
      return {
        'category': b.category,
        'budget': b.amount,
        'spent': spent,
        'percent': pct,
        'over': spent > b.amount,
      };
    }).toList();
  }

  Future<void> refreshAll() async {
    await Future.wait([
      fetchExpenses(),
      fetchBudgets(),
    ]);
  }

  Future<void> fetchExpenses() async {
    isLoading.value = true;
    try {
      final res = await http
          .get(Uri.parse('${AppConfig.getExpenses}?user_id=$userId'))
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        throw Exception('Server error: ${res.statusCode}');
      }

      final body = jsonDecode(res.body);

      if (body['success'] == true) {
        final data = body['data'] as List?;
        if (data != null) {
          expenses.value = data
              .map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>))
              .toList();
          // Sort by date (newest first)
          expenses.sort((a, b) => b.date.compareTo(a.date));
        } else {
          expenses.clear();
        }
        _updateBudgetProgress();
      } else {
        throw Exception(
            body['error'] ?? body['message'] ?? 'Failed to fetch expenses');
      }
    } catch (e) {
      _snack('Error', 'Could not load expenses', isError: true);
      expenses.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addExpense(ExpenseModel e) async {
    isLoading.value = true;
    try {
      final expenseJson = e.toJson();
      expenseJson['user_id'] = userId;

      final res = await http
          .post(
            Uri.parse(AppConfig.addExpense),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(expenseJson),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        throw Exception('Server error: ${res.statusCode}');
      }

      final body = jsonDecode(res.body);

      if (body['success'] == true) {
        await fetchExpenses();
        _snack('Success', 'Expense added successfully');
        return true;
      }
      _snack(
          'Error', body['error'] ?? body['message'] ?? 'Could not add expense',
          isError: true);
    } catch (e) {
      _snack('Error', 'Network error. Please try again.', isError: true);
    } finally {
      isLoading.value = false;
    }
    return false;
  }

  Future<void> deleteExpense(int id) async {
    isLoading.value = true;
    try {
      final res = await http
          .post(
            Uri.parse(AppConfig.deleteExpense),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'id': id, 'user_id': userId}),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        throw Exception('Server error: ${res.statusCode}');
      }

      final body = jsonDecode(res.body);

      if (body['success'] == true) {
        await fetchExpenses();
        _snack('Deleted', 'Entry removed successfully');
      } else {
        _snack('Error',
            body['error'] ?? body['message'] ?? 'Could not delete expense',
            isError: true);
      }
    } catch (e) {
      _snack('Error', 'Could not delete expense', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchBudgets() async {
    try {
      final res = await http
          .get(
            Uri.parse(
                '${AppConfig.budgets}?user_id=$userId&month=${currentMonth.value}'),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        throw Exception('Server error: ${res.statusCode}');
      }

      final body = jsonDecode(res.body);

      if (body['success'] == true) {
        final data = body['data'] as List?;
        if (data != null) {
          budgets.value = data
              .map((b) => BudgetModel.fromJson(b as Map<String, dynamic>))
              .toList();
        } else {
          budgets.clear();
        }
        _updateBudgetProgress();
      }
    } catch (e) {
      budgets.clear();
    }
  }

  Future<bool> saveBudget(String category, double amount) async {
    isLoading.value = true;
    try {
      final res = await http
          .post(
            Uri.parse(AppConfig.budgets), // Using the same budgets.php endpoint
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': userId,
              'category': category,
              'amount': amount,
              'month': currentMonth.value,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        throw Exception('Server error: ${res.statusCode}');
      }

      final body = jsonDecode(res.body);

      if (body['success'] == true) {
        await fetchBudgets();
        _snack('Saved', 'Budget updated successfully');
        return true;
      } else {
        _snack('Error',
            body['error'] ?? body['message'] ?? 'Could not save budget',
            isError: true);
      }
    } catch (e) {
      _snack('Error', 'Could not save budget', isError: true);
    } finally {
      isLoading.value = false;
    }
    return false;
  }

  Future<void> changeMonth(String month) async {
    currentMonth.value = month;
    await refreshAll();
  }

  void setFilter(String filter) {
    filterType.value = filter;
  }

  void _snack(String title, String msg, {bool isError = false}) {
    Get.snackbar(
      title,
      msg,
      backgroundColor:
          isError ? const Color(0xFFEF4444) : const Color(0xFF10B981),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
    );
  }
}
