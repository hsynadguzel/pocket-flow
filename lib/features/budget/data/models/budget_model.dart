import 'package:flutter/material.dart';
import '../../../../core/models/transaction_model.dart';

class Budget {
  final String category;
  final double spent;
  final double limit;

  const Budget({
    required this.category,
    required this.spent,
    required this.limit,
  });

  IconData get icon => Transaction.getCategoryIcon(category);

  double get progress {
    if (limit <= 0) return 0.0;
    return (spent / limit).clamp(0.0, 1.0);
  }
  bool get isOverBudget => spent > limit;
  bool get isNearLimit => progress >= 0.8;

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'limit_amount': limit,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map, {double spent = 0.0}) {
    return Budget(
      category: map['category'] as String,
      limit: (map['limit_amount'] as num).toDouble(),
      spent: spent,
    );
  }
}

class MockBudgetData {
  static const List<Map<String, dynamic>> defaultBudgets = [
    {'category': 'Market', 'limit_amount': 3000.0},
    {'category': 'Kira', 'limit_amount': 25000.0},
    {'category': 'Eğlence', 'limit_amount': 1000.0},
    {'category': 'Ulaşım', 'limit_amount': 1500.0},
    {'category': 'Yemek', 'limit_amount': 2000.0},
    {'category': 'Faturalar', 'limit_amount': 800.0},
  ];
}
