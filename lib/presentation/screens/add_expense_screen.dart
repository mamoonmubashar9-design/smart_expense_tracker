// lib/presentation/screens/add_expense_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../domain/models/expense_model.dart';
import '../providers/budget_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/income_provider.dart'; // 🔥 Imported to validate live income status

class AddExpenseScreen extends StatefulWidget {
  final Expense? expenseToEdit;

  const AddExpenseScreen({Key? key, this.expenseToEdit}) : super(key: key);

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<String> _categories = ['Food', 'Transport', 'Shopping', 'Entertainment', 'Bills', 'Others'];
  final List<String> _paymentMethods = ['Cash', 'Card'];

  String _selectedCategory = 'Food';
  String _selectedPaymentMethod = 'Cash';
  DateTime _selectedDate = DateTime.now();

  bool get isEditMode => widget.expenseToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final expense = widget.expenseToEdit!;
      _amountController.text = expense.amount.toStringAsFixed(0);
      _descriptionController.text = expense.description;
      _selectedDate = expense.date;

      if (_categories.contains(expense.category)) {
        _selectedCategory = expense.category;
      }
      if (_paymentMethods.contains(expense.paymentMethod)) {
        _selectedPaymentMethod = expense.paymentMethod;
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() {
        _selectedDate = pickedDate;
      });
    });
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;

    // 🔥 SECURITY BARRIER: Stop user if total income balance is 0 on data disk
    final currentTotalIncome = context.read<IncomeProvider>().totalIncome;
    if (currentTotalIncome <= 0) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Text('Action Denied'),
            ],
          ),
          content: const Text('First add income, your current total income balance is Rs. 0! Please record an income resource before logging any expenses.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      return; // Stops saving function instantly
    }

    final enteredAmount = double.parse(_amountController.text);
    final enteredDescription = _descriptionController.text;

    if (isEditMode) {
      final updatedExpense = Expense(
        id: widget.expenseToEdit!.id,
        amount: enteredAmount,
        category: _selectedCategory,
        date: _selectedDate,
        paymentMethod: _selectedPaymentMethod,
        description: enteredDescription,
      );

      context.read<ExpenseProvider>().updateExpense(updatedExpense);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense Log Updated Successfully!'), backgroundColor: Colors.blue),
      );
    } else {
      final newExpense = Expense(
        id: DateTime.now().toString(),
        amount: enteredAmount,
        category: _selectedCategory,
        date: _selectedDate,
        paymentMethod: _selectedPaymentMethod,
        description: enteredDescription,
      );

      // 1. Pehle BudgetProvider ka reference read karein
      final budgetProvider = context.read<BudgetProvider>();

// 2. Phir donon cheezon ko addExpense ke andar pass kar dein
      context.read<ExpenseProvider>().addExpense(newExpense, budgetProvider); //  Perfect!
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New Expense Added Successfully!'), backgroundColor: Colors.green),
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditMode ? 'Edit Expense' : 'Add Expense'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(labelText: 'Amount (Rs.)', prefixIcon: Icon(Icons.money), border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Please enter an amount';
                      if (double.tryParse(value) == null) return 'Please enter a valid number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Select Category', prefixIcon: Icon(Icons.category), border: OutlineInputBorder()),
                    items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val!),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedPaymentMethod,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Payment Method', prefixIcon: Icon(Icons.payment), border: OutlineInputBorder()),
                    items: _paymentMethods.map((method) => DropdownMenuItem(value: method, child: Text(method))).toList(),
                    onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(4)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                            const SizedBox(width: 10),
                            Text('Date: ${DateFormat('dd MMM yyyy').format(_selectedDate)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          ],
                        ),
                        TextButton(onPressed: _presentDatePicker, child: const Text('Choose Date', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description (Optional)', prefixIcon: Icon(Icons.description), border: OutlineInputBorder()),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saveForm,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: Text(isEditMode ? 'Save Changes' : 'Save Expense', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}