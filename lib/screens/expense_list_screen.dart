import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/expense_provider.dart';
import '../widgets/expense_tile.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<ExpenseProvider>().searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final provider = context.read<ExpenseProvider>();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: provider.selectedDateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      provider.setDateRangeFilter(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: '₹');
    final provider = context.watch<ExpenseProvider>();
    final expenses = provider.filteredExpenses;
    final selectedCategory = provider.selectedCategory;
    final dateRange = provider.selectedDateRange;

    final categories = ['All', ...ExpenseCategory.defaultCategories.map((c) => c.name)];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transactions',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: TextField(
              controller: _searchController,
              onChanged: (query) => provider.setSearchQuery(query),
              decoration: InputDecoration(
                hintText: 'Search title or notes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.4),
              ),
            ),
          ),

          // Category Chips & Date Filter Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Date Range Button Chip
                ActionChip(
                  avatar: Icon(
                    Icons.date_range,
                    size: 16,
                    color: dateRange != null
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.primary,
                  ),
                  label: Text(
                    dateRange == null
                        ? 'All Dates'
                        : '${DateFormat('MMM dd').format(dateRange.start)} - ${DateFormat('MMM dd').format(dateRange.end)}',
                  ),
                  backgroundColor: dateRange != null
                      ? Theme.of(context).colorScheme.primary
                      : null,
                  labelStyle: TextStyle(
                    color: dateRange != null
                        ? Theme.of(context).colorScheme.onPrimary
                        : null,
                    fontWeight: FontWeight.bold,
                  ),
                  onPressed: () => _pickDateRange(context),
                ),
                const SizedBox(width: 8),

                // Category Chips
                ...categories.map((cat) {
                  final isSelected = selectedCategory.toLowerCase() == cat.toLowerCase();
                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(cat),
                      onSelected: (_) {
                        provider.setCategoryFilter(cat);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

          // Summary bar for active search/filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${expenses.length} transaction${expenses.length == 1 ? '' : 's'} found',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                Row(
                  children: [
                    Text(
                      'Total: ${currencyFormatter.format(provider.totalSpent)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    if (selectedCategory != 'All' || dateRange != null || _searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.filter_alt_off, size: 18),
                        tooltip: 'Clear Filters',
                        onPressed: () {
                          _searchController.clear();
                          provider.clearFilters();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Transaction List View
          Expanded(
            child: expenses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No Expenses Found',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Try adjusting your search query or filters.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: expenses.length,
                    itemBuilder: (ctx, index) {
                      return ExpenseTile(expense: expenses[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
