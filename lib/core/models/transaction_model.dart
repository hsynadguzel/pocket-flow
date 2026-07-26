import 'package:flutter/material.dart';

class Transaction {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final bool isIncome;
  final String category;

  const Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.isIncome,
    required this.category,
  });

  IconData get icon => getCategoryIcon(category);

  static IconData getCategoryIcon(String category) {
    switch (category) {
      case 'Market':
        return Icons.shopping_basket_rounded;
      case 'Ulaşım':
        return Icons.directions_bus_rounded;
      case 'Eğlence':
        return Icons.movie_rounded;
      case 'Kira':
        return Icons.home_rounded;
      case 'Maaş':
        return Icons.work_rounded;
      case 'Yemek':
        return Icons.restaurant_rounded;
      case 'Eğitim':
        return Icons.book_rounded;
      case 'Fatura':
      case 'Faturalar':
        return Icons.receipt_long_rounded;
      case 'Ek Gelir':
        return Icons.card_giftcard_rounded;
      case 'Sağlık':
        return Icons.medical_services_rounded;
      case 'Freelance':
        return Icons.computer_rounded;
      case 'Diğer':
      default:
        return Icons.more_horiz_rounded;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'is_income': isIncome ? 1 : 0,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
      isIncome: (map['is_income'] as int) == 1,
    );
  }
}
