// lib/presentation/screens/expense_history_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../domain/models/expense_model.dart';
import '../providers/expense_provider.dart';
import 'add_expense_screen.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({Key? key}) : super(key: key);

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Re-loads expenses directly from disk box storage on screen boot
    Future.microtask(() {
      if (mounted) {
        context.read<ExpenseProvider>().loadExpenses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final expensesList = expenseProvider.expenses;
    final totalExpenses = expenseProvider.totalExpenses; // Dynamic live summation

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Ledger Logs'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔴 Top Card Banner (Matches Income Dashboard perfectly for total expenses)
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Card(
              elevation: 4,
              color: Colors.red.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.red.shade100,
                          child: const Icon(Icons.arrow_downward, color: Colors.red),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Expenses',
                              style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rs. ${totalExpenses.toStringAsFixed(0)}', // Live Total Display
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Text(
                      '${expensesList.length} Logs',
                      style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Divider(height: 1, thickness: 1),

          // Bottom List Layer with dynamic rendering handlers
          Expanded(
            child: expensesList.isEmpty
                ? const Center(
              child: Text(
                'No expense transactions recorded yet.',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
                : ListView.builder(
              itemCount: expensesList.length,
              itemBuilder: (context, index) {
                final expense = expensesList[index];

                // 🔴 SWIPE LEFT TO DELETE (Dismissible framework matching Income layout)
                return Dismissible(
                  key: Key(expense.id),
                  direction: DismissDirection.endToStart, // Swipe right-to-left only
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20.0),
                    child: const Icon(Icons.delete, color: Colors.white, size: 28),
                  ),
                  onDismissed: (direction) {
                    context.read<ExpenseProvider>().deleteExpense(expense.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${expense.category} deleted successfully'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    elevation: 2,
                    child: ListTile(
                      // 🔴 TAP TO EDIT ANYWHERE ON THE TILE
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => AddExpenseScreen(expenseToEdit: expense),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: Colors.red.shade100,
                        child: Text(
                          expense.category.isNotEmpty ? expense.category[0].toUpperCase() : 'E',
                          style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        expense.description.isEmpty ? expense.category : expense.description,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${DateFormat('dd MMM yyyy').format(expense.date)} • via ${expense.paymentMethod}',
                      ),
                      trailing: Text(
                        'Rs. ${expense.amount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // Floating Action Button to Add New Expenses smoothly
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
          );
        },
      ),
    );
  }
}