import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../domain/models/income_model.dart';
import '../providers/income_provider.dart';

class EditIncomeScreen extends StatefulWidget {
  final Income income;
  const EditIncomeScreen({super.key, required this.income});

  @override
  State<EditIncomeScreen> createState() => _EditIncomeScreenState();
}

class _EditIncomeScreenState extends State<EditIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late String _selectedSource;
  late DateTime _selectedDate;

  final List<String> _sources = ['Salary', 'Freelance', 'Business', 'Investments', 'Others'];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.income.amount.toStringAsFixed(0));
    _descriptionController = TextEditingController(text: widget.income.description);
    _selectedSource = widget.income.source;
    _selectedDate = widget.income.date;
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _updateData() {
    if (!_formKey.currentState!.validate()) return;

    final updatedIncome = widget.income.copyWith(
      amount: double.parse(_amountController.text),
      source: _selectedSource,
      date: _selectedDate,
      description: _descriptionController.text,
    );

    context.read<IncomeProvider>().updateIncome(updatedIncome);
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Income')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount (Rs.)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter amount';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedSource,
                decoration: const InputDecoration(labelText: 'Source', border: OutlineInputBorder()),
                items: _sources.map((src) => DropdownMenuItem(value: src, child: Text(src))).toList(),
                onChanged: (value) => setState(() => _selectedSource = value!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text('Date: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}', style: const TextStyle(fontSize: 16)),
                  ),
                  TextButton(onPressed: _pickDate, child: const Text('Change Date', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _updateData,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Colors.green),
                child: const Text('Update Income', style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}