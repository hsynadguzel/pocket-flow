import 'package:flutter/material.dart';
import '../../../core/models/transaction_model.dart';
export '../../../core/models/transaction_model.dart';

class DashboardData {
  static const double totalIncome = 12500.00;
  static const double totalExpense = 4350.50;
  static double get totalBalance => totalIncome - totalExpense;

  static final List<Transaction> recentTransactions = [
    Transaction(
      id: '1',
      title: 'Market Alışverişi',
      amount: 450.00,
      date: DateTime.now().subtract(const Duration(hours: 2)),
      isIncome: false,
      icon: Icons.shopping_basket_rounded,
      category: 'Market',
    ),
    Transaction(
      id: '2',
      title: 'Freelance Ödeme',
      amount: 3500.00,
      date: DateTime.now().subtract(const Duration(days: 1)),
      isIncome: true,
      icon: Icons.computer_rounded,
      category: 'Freelance',
    ),
    Transaction(
      id: '3',
      title: 'Netflix Üyeliği',
      amount: 159.99,
      date: DateTime.now().subtract(const Duration(days: 2)),
      isIncome: false,
      icon: Icons.movie_rounded,
      category: 'Eğlence',
    ),
    Transaction(
      id: '4',
      title: 'Kira',
      amount: 2500.00,
      date: DateTime.now().subtract(const Duration(days: 3)),
      isIncome: false,
      icon: Icons.home_rounded,
      category: 'Kira',
    ),
    Transaction(
      id: '5',
      title: 'Eski Borç Ödemesi',
      amount: 500.00,
      date: DateTime.now().subtract(const Duration(days: 4)),
      isIncome: true,
      icon: Icons.attach_money_rounded,
      category: 'Diğer',
    ),
  ];

  static const List<double> incomeData = [500, 1200, 800, 400, 200, 1000, 1200];
  static const List<double> expenseData = [300, 500, 200, 800, 100, 400, 600];
}
