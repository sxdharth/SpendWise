import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/expense_provider.dart';

class SetBudgetBottomSheet extends StatefulWidget {
  const SetBudgetBottomSheet({super.key});

  @override
  State<SetBudgetBottomSheet> createState() => _SetBudgetBottomSheetState();
}

class _SetBudgetBottomSheetState extends State<SetBudgetBottomSheet> {
  late String _selectedCategory;
  final _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedCategory = ExpenseCategory.defaultCategories.first.name;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _saveBudget() {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount != null && amount > 0) {
      context.read<ExpenseProvider>().setBudget(_selectedCategory, amount);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Set budget for $_selectedCategory to ₹$amount'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgets = context.watch<ExpenseProvider>().budgets;
    final currentBudget = budgets[_selectedCategory] ?? 0.0;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Set Category Budget',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: const InputDecoration(
              labelText: 'Select Category',
              prefixIcon: Icon(Icons.category),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            items: ExpenseCategory.defaultCategories.map((cat) {
              return DropdownMenuItem<String>(
                value: cat.name,
                child: Row(
                  children: [
                    Icon(cat.icon, color: cat.color, size: 20),
                    const SizedBox(width: 8),
                    Text(cat.name),
                  ],
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _selectedCategory = val;
                  final b = budgets[val];
                  if (b != null) {
                    _amountController.text = b.toString();
                  } else {
                    _amountController.clear();
                  }
                });
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Monthly Limit (₹)',
              hintText: currentBudget > 0
                  ? 'Current: ₹${currentBudget.toStringAsFixed(2)}'
                  : 'Enter limit...',
              prefixIcon: const Icon(Icons.currency_rupee),
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _saveBudget,
            icon: const Icon(Icons.save),
            label: const Text(
              'Save Budget',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
