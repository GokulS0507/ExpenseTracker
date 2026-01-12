import 'package:flutter/material.dart';

enum TransactionType { income, expense }

class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}

class AppTransaction {
  final String id;
  final double amount;
  final String categoryId;
  final DateTime date;
  final String notes;
  final TransactionType type;

  AppTransaction({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.notes = '',
    required this.type,
  });

  AppTransaction copyWith({
    String? id,
    double? amount,
    String? categoryId,
    DateTime? date,
    String? notes,
    TransactionType? type,
  }) {
    return AppTransaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'notes': notes,
      'type': type.index,
    };
  }

  factory AppTransaction.fromMap(Map<String, dynamic> map) {
    return AppTransaction(
      id: map['id'],
      amount: map['amount'],
      categoryId: map['categoryId'],
      date: DateTime.parse(map['date']),
      notes: map['notes'] ?? '',
      type: TransactionType.values[map['type']],
    );
  }
}
