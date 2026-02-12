import 'package:flutter/material.dart';

class Budget {
  final String category;
  final double spent;
  final double limit;
  final IconData icon;

  const Budget({
    required this.category,
    required this.spent,
    required this.limit,
    required this.icon,
  });

  double get progress => (spent / limit).clamp(0.0, 1.0);
  bool get isOverBudget => spent > limit;
  bool get isNearLimit => progress >= 0.8;
}

class MockBudgetData {
  static const List<Budget> budgets = [
    Budget(
      category: 'Market',
      spent: 2500,
      limit: 3000,
      icon: Icons.shopping_basket_rounded,
    ),
    Budget(
      category: 'Kira',
      spent: 25000,
      limit: 25000,
      icon: Icons.home_rounded,
    ),
    Budget(
      category: 'Eğlence',
      spent: 800,
      limit: 1000,
      icon: Icons.confirmation_number_rounded,
    ),
    Budget(
      category: 'Ulaşım',
      spent: 450,
      limit: 1500,
      icon: Icons.directions_car_rounded,
    ),
    Budget(
      category: 'Yemek',
      spent: 1200,
      limit: 2000,
      icon: Icons.restaurant_rounded,
    ),
    Budget(
      category: 'Faturalar',
      spent: 850,
      limit: 800,
      icon: Icons.receipt_long_rounded,
    ),
  ];
}
