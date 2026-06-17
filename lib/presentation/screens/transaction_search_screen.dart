// lib/presentation/screens/transaction_search_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../providers/filter_provider.dart';

class TransactionSearchScreen extends StatelessWidget {
  const TransactionSearchScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final filterProvider = context.watch<FilterProvider>();

    final filteredList = filterProvider.getFilteredExpenses(expenseProvider.expenses);

    final List<String> categories = ['All', 'Food', 'Transport', 'Shopping', 'Entertainment', 'Bills', 'Others'];
    final List<String> paymentMethods = ['All', 'Cash', 'Card'];

    return Scaffold(
      appBar: AppBar(title: const Text('Search & Filters'), centerTitle: true),
      body: Column(
        children: [
          // Filter Settings UI Card Panel
          Card(
            margin: const EdgeInsets.all(12.0),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  // Search Bar Input Field
                  TextField(
                    onChanged: (val) => filterProvider.setSearchQuery(val),
                    decoration: InputDecoration(
                      labelText: 'Search dynamic references...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: filterProvider.searchQuery.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => filterProvider.setSearchQuery(''),
                      )
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 🔥 FIXED ROW OVERFLOW: Added Flexible scaling and small fonts to prevent collision
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: filterProvider.selectedCategory,
                          isExpanded: true, // Prevents text overflow inside dropdown
                          style: const TextStyle(fontSize: 13, color: Colors.black), // Slightly smaller font for safety
                          decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8)
                          ),
                          items: categories.map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c, overflow: TextOverflow.ellipsis)
                          )).toList(),
                          onChanged: (val) => filterProvider.setCategory(val!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: filterProvider.selectedPaymentMethod,
                          isExpanded: true, // Prevents text overflow inside dropdown
                          style: const TextStyle(fontSize: 13, color: Colors.black), // Slightly smaller font for safety
                          decoration: const InputDecoration(
                              labelText: 'Method',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8)
                          ),
                          items: paymentMethods.map((pm) => DropdownMenuItem(
                              value: pm,
                              child: Text(pm, overflow: TextOverflow.ellipsis)
                          )).toList(),
                          onChanged: (val) => filterProvider.setPaymentMethod(val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Date Filter Toggle Buttons Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.calendar_month, size: 18),
                        label: Text(
                          filterProvider.selectedDateRange == null
                              ? 'Pick Date Range'
                              : '${DateFormat('dd/MM').format(filterProvider.selectedDateRange!.start)} - ${DateFormat('dd/MM').format(filterProvider.selectedDateRange!.end)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now().add(const Duration(days: 1)),
                          );
                          filterProvider.setDateRange(picked);
                        },
                      ),
                      if (filterProvider.selectedDateRange != null ||
                          filterProvider.selectedCategory != 'All' ||
                          filterProvider.selectedPaymentMethod != 'All' ||
                          filterProvider.searchQuery.isNotEmpty)
                        TextButton(
                          onPressed: () => filterProvider.resetFilters(),
                          child: const Text('Reset All', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                        )
                    ],
                  )
                ],
              ),
            ),
          ),

          // Dynamic Result Rendering List View Layer
          Expanded(
            child: filteredList.isEmpty
                ? const Center(child: Text('No transaction logs match criteria.'))
                : ListView.builder(
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final exp = filteredList[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Text(exp.category[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                    ),
                    title: Text(exp.description.isEmpty ? exp.category : exp.description, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${DateFormat('dd MMM yyyy').format(exp.date)} • via ${exp.paymentMethod}'),
                    trailing: Text('Rs. ${exp.amount.toStringAsFixed(0)}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}