import 'package:flutter/material.dart';
import '../../domain/models/expense_model.dart';

class FilterProvider extends ChangeNotifier {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedPaymentMethod = 'All';
  DateTimeRange? _selectedDateRange;

  // Getters
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedPaymentMethod => _selectedPaymentMethod;
  DateTimeRange? get selectedDateRange => _selectedDateRange;

  // Setters with state notifications
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  void setDateRange(DateTimeRange? range) {
    _selectedDateRange = range;
    notifyListeners();
  }

  // Clear all active filters setup
  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _selectedPaymentMethod = 'All';
    _selectedDateRange = null;
    notifyListeners();
  }

  // 🔥 Absolute Complete Filter & Search Processing Core Logic
  List<Expense> getFilteredExpenses(List<Expense> allExpenses) {
    return allExpenses.where((expense) {
      // 1. Search Query filter (matches description or category)
      final matchesSearch = expense.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          expense.category.toLowerCase().contains(_searchQuery.toLowerCase());

      // 2. Category filter
      final matchesCategory = _selectedCategory == 'All' ||
          expense.category.toLowerCase() == _selectedCategory.toLowerCase();

      // 3. Payment Method filter
      final matchesPayment = _selectedPaymentMethod == 'All' ||
          expense.paymentMethod.toLowerCase() == _selectedPaymentMethod.toLowerCase();

      // 4. Date Range filter
      bool matchesDate = true;
      if (_selectedDateRange != null) {
        final expDate = DateTime(expense.date.year, expense.date.month, expense.date.day);
        final startDate = DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day);
        final endDate = DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day);

        matchesDate = (expDate.isAtSameMomentAs(startDate) || expDate.isAfter(startDate)) &&
            (expDate.isAtSameMomentAs(endDate) || expDate.isBefore(endDate));
      }

      return matchesSearch && matchesCategory && matchesPayment && matchesDate;
    }).toList();
  }
}