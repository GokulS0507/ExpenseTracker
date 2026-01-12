import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../services/encryption_service.dart';

class ExpenseProvider with ChangeNotifier {
  List<AppTransaction> _transactions = [];

  List<AppTransaction> get transactions {
    final sortedList = [..._transactions];
    sortedList.sort((a, b) => b.date.compareTo(a.date));
    return sortedList;
  }

  ExpenseProvider() {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encryptedData = prefs.getString('transactions');
    if (encryptedData != null) {
      try {
        // Try decrypting
        final String jsonString = EncryptionService().decryptData(encryptedData);
        if (jsonString.isNotEmpty) {
          final List<dynamic> decoded = jsonDecode(jsonString);
          _transactions = decoded.map((item) => AppTransaction.fromMap(item)).toList();
          notifyListeners();
        }
      } catch (e) {
        // Fallback or data corruption handling
        debugPrint('Error decrypting transactions: $e');
      }
    }
  }

  Future<void> _saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = jsonEncode(_transactions.map((t) => t.toMap()).toList());
    final String encryptedData = EncryptionService().encryptData(jsonString);
    await prefs.setString('transactions', encryptedData);
  }

  double get totalIncome {
    return _transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get totalExpenses {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get totalBalance => totalIncome - totalExpenses;

  List<AppTransaction> getTransactionsByMonth(DateTime month) {
    return _transactions.where((t) {
      return t.date.year == month.year && t.date.month == month.month;
    }).toList();
  }

  void addTransaction(AppTransaction transaction) {
    _transactions.add(transaction);
    _saveTransactions();
    notifyListeners();
  }

  void deleteTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
    _saveTransactions();
    notifyListeners();
  }

  void updateTransaction(AppTransaction transaction) {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      _saveTransactions();
      notifyListeners();
    }
  }
}
