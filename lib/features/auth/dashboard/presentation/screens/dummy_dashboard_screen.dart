// lib/features/auth/dashboard/presentation/screens/dummy_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../presentation/providers/expense_provider.dart';
import '../../../../../presentation/providers/income_provider.dart';
import '../../../../../presentation/screens/expense_history_screen.dart';
import '../../../../../presentation/screens/income_history_screen.dart';
import '../../../../../presentation/screens/budget_screen.dart';
import '../../../../../presentation/screens/analytics_screen.dart';
import '../../../../../presentation/screens/transaction_search_screen.dart';
import '../../../presentation/providers/auth_provider.dart';

class DummyDashboardScreen extends StatefulWidget {
  const DummyDashboardScreen({Key? key}) : super(key: key);

  @override
  State<DummyDashboardScreen> createState() => _DummyDashboardScreenState();
}

class _DummyDashboardScreenState extends State<DummyDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // 🔥 FIXED BOOT SYNC: Forces providers to grab raw database files the second dashboard renders
    Future.microtask(() {
      if (mounted) {
        context.read<IncomeProvider>().loadIncomes();
        context.read<ExpenseProvider>().loadExpenses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final incomeWatch = context.watch<IncomeProvider>();
    final expenseWatch = context.watch<ExpenseProvider>();

    final double totalIncome = incomeWatch.totalIncome;
    final double totalExpenses = expenseWatch.totalExpenses;
    final double savings = totalIncome - totalExpenses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finance Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Net Savings Status Banner Card
            Card(
              elevation: 6,
              color: savings >= 0 ? Colors.blue.shade700 : Colors.red.shade700,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Text('Net Savings / Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(
                      'Rs. ${savings.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Total Income / Total Expense Grid View
            Row(
              children: [
                Expanded(
                  child: Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.arrow_upward, color: Colors.green, size: 24),
                          const SizedBox(height: 6),
                          const Text('Total Income', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text('Rs. ${totalIncome.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.arrow_downward, color: Colors.red, size: 24),
                          const SizedBox(height: 6),
                          const Text('Total Expenses', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text('Rs. ${totalExpenses.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 3. Navigation Selection Links
            const Text('Modules Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            ListTile(
              leading: const Icon(Icons.account_balance_wallet, color: Colors.green),
              title: const Text('Manage Income Layer'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              tileColor: Colors.grey.shade100,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const IncomeHistoryScreen()));
              },
            ),
            const SizedBox(height: 12),

            ListTile(
              leading: const Icon(Icons.money_off, color: Colors.red),
              title: const Text('Manage Expense Layer'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              tileColor: Colors.grey.shade100,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ExpenseHistoryScreen()));
              },
            ),
            const SizedBox(height: 12),

            ListTile(
              leading: const Icon(Icons.pie_chart, color: Colors.blue),
              title: const Text('Budget Target System'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              tileColor: Colors.grey.shade100,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetScreen())),
            ),
            const SizedBox(height: 12),

            ListTile(
              leading: const Icon(Icons.analytics, color: Colors.purple),
              title: const Text('View Financial Analytics (Charts)'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              tileColor: Colors.grey.shade100,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen())),
            ),
            const SizedBox(height: 12),

            ListTile(
              leading: const Icon(Icons.search, color: Colors.deepOrange),
              title: const Text('Search & Filter Transactions'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              tileColor: Colors.grey.shade100,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionSearchScreen())),
            ),
          ],
        ),
      ),
    );
  }
}