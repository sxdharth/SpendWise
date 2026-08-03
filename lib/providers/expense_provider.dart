import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/database_helper.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _allExpenses = [];
  Map<String, double> _budgets = {};
  
  String _searchQuery = '';
  String _selectedCategory = 'All';
  DateTimeRange? _selectedDateRange;
  bool _isLoading = false;

  List<Expense> get allExpenses => _allExpenses;
  Map<String, double> get budgets => _budgets;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  DateTimeRange? get selectedDateRange => _selectedDateRange;

  // Filtered expenses based on search, category, and date range
  List<Expense> get filteredExpenses {
    return _allExpenses.where((expense) {
      // 1. Text Search matching title or note
      final query = _searchQuery.toLowerCase().trim();
      final matchesSearch = query.isEmpty ||
          expense.title.toLowerCase().contains(query) ||
          (expense.note != null && expense.note!.toLowerCase().contains(query));

      // 2. Category Filter
      final matchesCategory = _selectedCategory == 'All' ||
          expense.category.toLowerCase() == _selectedCategory.toLowerCase();

      // 3. Date Range Filter
      bool matchesDate = true;
      if (_selectedDateRange != null) {
        final start = DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day);
        final end = DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day, 23, 59, 59);
        matchesDate = expense.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
            expense.date.isBefore(end);
      }

      return matchesSearch && matchesCategory && matchesDate;
    }).toList();
  }

  // --- Metrics ---
  double get totalSpent {
    return filteredExpenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  double get currentMonthSpent {
    final now = DateTime.now();
    return _allExpenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  Map<String, double> get categoryTotals {
    final Map<String, double> totals = {};
    for (var expense in filteredExpenses) {
      totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  Map<String, double> get currentMonthCategoryTotals {
    final now = DateTime.now();
    final Map<String, double> totals = {};
    for (var expense in _allExpenses) {
      if (expense.date.year == now.year && expense.date.month == now.month) {
        totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
      }
    }
    return totals;
  }

  // --- DB Actions ---
  Future<void> fetchExpenses() async {
    _isLoading = true;
    notifyListeners();

    _allExpenses = await DatabaseHelper.instance.getAllExpenses();
    _budgets = await DatabaseHelper.instance.getBudgets();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    await DatabaseHelper.instance.insertExpense(expense);
    await fetchExpenses();
  }

  Future<void> updateExpense(Expense expense) async {
    await DatabaseHelper.instance.updateExpense(expense);
    await fetchExpenses();
  }

  Future<void> deleteExpense(int id) async {
    await DatabaseHelper.instance.deleteExpense(id);
    await fetchExpenses();
  }

  Future<void> setBudget(String category, double limit) async {
    await DatabaseHelper.instance.setBudget(category, limit);
    _budgets[category] = limit;
    notifyListeners();
  }

  // --- Filter Modifiers ---
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setDateRangeFilter(DateTimeRange? range) {
    _selectedDateRange = range;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _selectedDateRange = null;
    notifyListeners();
  }
}
