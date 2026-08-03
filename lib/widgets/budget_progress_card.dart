import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/expense_provider.dart';
import 'set_budget_bottom_sheet.dart';

class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: '₹');
    final provider = context.watch<ExpenseProvider>();
    final budgets = provider.budgets;
    final monthTotals = provider.currentMonthCategoryTotals;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Monthly Budgets',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      builder: (_) => const SetBudgetBottomSheet(),
                    );
                  },
                  icon: const Icon(Icons.tune, size: 18),
                  label: const Text('Edit'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (budgets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Text(
                  'No monthly budgets set yet. Tap "Edit" to set target limits.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              )
            else
              Column(
                children: budgets.entries.map((entry) {
                  final catName = entry.key;
                  final limit = entry.value;
                  final spent = monthTotals[catName] ?? 0.0;
                  final ratio = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
                  final isOver = spent > limit;
                  final isNear = spent >= (limit * 0.8) && !isOver;

                  final categoryObj = ExpenseCategory.getByName(catName);

                  Color progressColor = categoryObj.color;
                  if (isOver) {
                    progressColor = Colors.red;
                  } else if (isNear) {
                    progressColor = Colors.orange;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(categoryObj.icon, size: 16, color: categoryObj.color),
                                const SizedBox(width: 6),
                                Text(
                                  catName,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            Text(
                              '${currencyFormatter.format(spent)} / ${currencyFormatter.format(limit)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isOver
                                    ? Colors.red
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 8,
                            backgroundColor: progressColor.withOpacity(0.15),
                            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                          ),
                        ),
                        if (isOver)
                          const Padding(
                            padding: EdgeInsets.only(top: 4.0),
                            child: Text(
                              '⚠️ Over budget by limit threshold!',
                              style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
