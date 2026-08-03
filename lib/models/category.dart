import 'package:flutter/material.dart';

class ExpenseCategory {
  final String name;
  final IconData icon;
  final Color color;

  const ExpenseCategory({
    required this.name,
    required this.icon,
    required this.color,
  });

  static const List<ExpenseCategory> defaultCategories = [
    ExpenseCategory(
      name: 'Food',
      icon: Icons.restaurant,
      color: Colors.orange,
    ),
    ExpenseCategory(
      name: 'Transport',
      icon: Icons.directions_bus,
      color: Colors.blue,
    ),
    ExpenseCategory(
      name: 'Bills',
      icon: Icons.receipt_long,
      color: Colors.redAccent,
    ),
    ExpenseCategory(
      name: 'Shopping',
      icon: Icons.shopping_bag,
      color: Colors.purple,
    ),
    ExpenseCategory(
      name: 'Entertainment',
      icon: Icons.movie,
      color: Colors.teal,
    ),
    ExpenseCategory(
      name: 'Health',
      icon: Icons.medical_services,
      color: Colors.green,
    ),
    ExpenseCategory(
      name: 'Education',
      icon: Icons.school,
      color: Colors.amber,
    ),
    ExpenseCategory(
      name: 'Other',
      icon: Icons.more_horiz,
      color: Colors.blueGrey,
    ),
  ];

  static ExpenseCategory getByName(String name) {
    return defaultCategories.firstWhere(
      (cat) => cat.name.toLowerCase() == name.toLowerCase(),
      orElse: () => const ExpenseCategory(
        name: 'Other',
        icon: Icons.more_horiz,
        color: Colors.blueGrey,
      ),
    );
  }
}
