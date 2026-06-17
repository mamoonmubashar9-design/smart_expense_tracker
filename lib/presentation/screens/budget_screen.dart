import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/budget_model.dart';
import '../providers/budget_provider.dart';
import '../providers/expense_provider.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({Key? key}) : super(key: key);

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _amountController = TextEditingController();
  String _selectedCategory = 'Monthly';

  // 🔥 Clean Synced Array with Add Expense (Fuel replaced with Transport)
  final List<String> _categories = ['Monthly', 'Food', 'Transport', 'Shopping', 'Entertainment', 'Bills', 'Others'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<BudgetProvider>().loadBudgets();
        context.read<ExpenseProvider>().loadExpenses();
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _saveBudget() {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty || double.tryParse(amountText) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget amount'), backgroundColor: Colors.red),
      );
      return;
    }

    final provider = context.read<BudgetProvider>();
    final newBudget = Budget(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      limitAmount: double.parse(amountText),
      category: _selectedCategory,
      monthYear: provider.currentMonthYear,
    );

    provider.setBudget(newBudget);
    _amountController.clear();
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Budget updated for $_selectedCategory successfully!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgetProvider = context.watch<BudgetProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();

    final double overallLimit = budgetProvider.getMonthlyBudgetLimit();
    final double overallExpense = expenseProvider.totalExpenses;
    final double overallRemaining = overallLimit - overallExpense;
    final double overallPercentage = overallLimit > 0 ? (overallExpense / overallLimit) : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Budget Planning'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Target Setup Box
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Set Limits Configuration', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedCategory,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Target Type',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                            ),
                            items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))).toList(),
                            onChanged: (val) => setState(() => _selectedCategory = val!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Amount (Rs.)',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _saveBudget,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12)
                      ),
                      child: const Text('Save / Update Target', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Master Month Card Tracker
            const Text('Monthly Overall Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Card(
              color: overallRemaining >= 0 ? Colors.blue.shade50 : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Limit: Rs. ${overallLimit.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('Used: Rs. ${overallExpense.toStringAsFixed(0)}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: overallPercentage > 1.0 || overallLimit == 0 ? 1.0 : overallPercentage,
                      color: overallPercentage >= 1.0 || overallLimit == 0 ? Colors.red.shade700 : Colors.blue,
                      backgroundColor: Colors.grey.shade300,
                      minHeight: 10,
                    ),
                    const SizedBox(height: 14),

                    overallLimit == 0
                        ? const Text(
                      "⚠️ Please set Monthly Limit target to activate tracking!",
                      style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13),
                      textAlign: TextAlign.center,
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        overallRemaining >= 0
                            ? Text('Remaining: Rs. ${overallRemaining.toStringAsFixed(0)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
                            : Text('Budget Exceeded by Rs. ${(overallRemaining.abs()).toStringAsFixed(0)}! ⚠️', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13)),
                        Text(
                            overallPercentage > 0 ? '${(overallPercentage * 100).toStringAsFixed(1)}% Used' : '0% Used',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Categories Targets Health
            const Text('Categories Targets Health', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                if (cat == 'Monthly') return const SizedBox.shrink();

                final double catLimit = budgetProvider.getCategoryBudgetLimit(cat);
                if (catLimit == 0) return const SizedBox.shrink();

                final double catExpense = expenseProvider.expenses
                    .where((e) => e.category.toLowerCase() == cat.toLowerCase())
                    .fold(0.0, (sum, item) => sum + item.amount);

                final double catPct = catExpense / catLimit;
                final double catRem = catLimit - catExpense;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(cat, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('Rs. ${catExpense.toStringAsFixed(0)} / ${catLimit.toStringAsFixed(0)}', style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: catPct > 1.0 ? 1.0 : catPct,
                          color: catPct >= 1.0 ? Colors.red.shade700 : Colors.orange,
                          backgroundColor: Colors.grey.shade200,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            catRem >= 0
                                ? Text('Rem: Rs. ${catRem.toStringAsFixed(0)}', style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.w600))
                                : Text('Limit Over by Rs. ${(catRem.abs()).toStringAsFixed(0)}! ⚠️', style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                            Text('${(catPct * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}