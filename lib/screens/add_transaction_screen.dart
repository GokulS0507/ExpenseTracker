import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../constants/app_constants.dart';
import '../services/notification_service.dart';

class AddTransactionScreen extends StatefulWidget {
  final AppTransaction? transaction;
  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late double _amount;
  late String _categoryId;
  late DateTime _date;
  late String _notes;
  late TransactionType _type;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _amount = widget.transaction!.amount;
      _categoryId = widget.transaction!.categoryId;
      _date = widget.transaction!.date;
      _notes = widget.transaction!.notes;
      _type = widget.transaction!.type;
    } else {
      _amount = 0.0;
      _type = TransactionType.expense;
      _categoryId = AppConstants.expenseCategories.first.id;
      _date = DateTime.now();
      _notes = '';
    }
  }

  Future<void> _sendNotification(String title, String body) async {
    final prefs = await SharedPreferences.getInstance();
    final notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
    if (notificationsEnabled) {
      await NotificationService().showTransactionNotification(
        title: title,
        body: body,
      );
    }
  }

  void _submitData() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final provider = context.read<ExpenseProvider>();
      final settings = context.read<SettingsProvider>();
      final currency = settings.currencySymbol;

      final transaction = AppTransaction(
        id: widget.transaction?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        amount: _amount,
        categoryId: _categoryId,
        date: _date,
        notes: _notes,
        type: _type,
      );

      final category = AppConstants.allCategories.firstWhere((c) => c.id == _categoryId);

      if (widget.transaction != null) {
        provider.updateTransaction(transaction);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Transaction updated successfully!'),
            backgroundColor: Theme.of(context).primaryColor,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        provider.addTransaction(transaction);
        
        // Check for expense limit
        if (_type == TransactionType.expense && settings.expenseLimit > 0) {
           final currentMonth = _date;
           final monthlyExpenses = provider.getTransactionsByMonth(currentMonth)
               .where((t) => t.type == TransactionType.expense)
               .fold(0.0, (sum, t) => sum + t.amount);
           
           // We just added the transaction, so monthlyExpenses includes it
           if (monthlyExpenses >= settings.expenseLimit) {
             await _sendNotification(
               '⚠️ Expense Limit Alert',
               'You have reached your monthly limit of $currency${settings.expenseLimit.toStringAsFixed(0)}! Current: $currency${monthlyExpenses.toStringAsFixed(0)}',
             );
           } else if (monthlyExpenses >= settings.expenseLimit * 0.9) {
             // 90% warning
             await _sendNotification(
               '⚠️ Approaching Limit',
               'You have used 90% of your budget. Current: $currency${monthlyExpenses.toStringAsFixed(0)}',
             );
           } else {
              // Normal notification
              await _sendNotification(
                '💸 Expense Added',
                '${category.name}: $currency${_amount.toStringAsFixed(2)}',
              );
           }
        } else {
             await _sendNotification(
              _type == TransactionType.income ? '💰 Income Added' : '💸 Expense Added',
              '${category.name}: $currency${_amount.toStringAsFixed(2)}',
            );
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_type == TransactionType.income 
              ? 'Income added: +$currency${_amount.toStringAsFixed(2)}' 
              : 'Expense added: -$currency${_amount.toStringAsFixed(2)}'),
            backgroundColor: _type == TransactionType.income ? Colors.green : Theme.of(context).primaryColor,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final selectedCategory = AppConstants.allCategories.firstWhere(
      (c) => c.id == _categoryId,
      orElse: () => _type == TransactionType.income 
          ? AppConstants.incomeCategories.first 
          : AppConstants.expenseCategories.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction != null ? 'Edit Transaction' : (_type == TransactionType.expense ? 'Add Expense' : 'Add Income')),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type Selector
              Center(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? Colors.white10 
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTypeButton('Expense', TransactionType.expense),
                      _buildTypeButton('Income', TransactionType.income),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Amount Input
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      settings.currencySymbol,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: widget.transaction != null ? _amount.toString() : '',
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          border: InputBorder.none,
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Enter amount';
                          final parsed = double.tryParse(val);
                          if (parsed == null) return 'Invalid amount';
                          if (parsed <= 0) return 'Must be positive';
                          if (parsed > 999999999) return 'Amount too large';
                          return null;
                        },
                        onSaved: (val) => _amount = double.parse(val!),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Category Selector
              _buildInputLabel('Category'),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selectedCategory.color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(selectedCategory.icon, color: selectedCategory.color),
                ),
                title: Text(selectedCategory.name, style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87,
                )),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: _showCategoryPicker,
              ),
              const Divider(height: 32),

              // Date & Time Picker
              _buildInputLabel('Date & Time'),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.white10 
                              : Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.calendar_month, color: Color(0xFF8B5CF6), size: 20),
                      ),
                      title: Text(DateFormat('MMM dd, yyyy').format(_date), style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87,
                      )),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            _date = DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                              _date.hour,
                              _date.minute,
                            );
                          });
                        }
                      },
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.white10 
                              : Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.access_time, color: Color(0xFF8B5CF6), size: 20),
                      ),
                      title: Text(DateFormat('hh:mm a').format(_date), style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87,
                      )),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(_date),
                        );
                        if (picked != null) {
                          setState(() {
                            _date = DateTime(
                              _date.year,
                              _date.month,
                              _date.day,
                              picked.hour,
                              picked.minute,
                            );
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),

              // Notes Input
              _buildInputLabel('Notes'),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _notes,
                decoration: InputDecoration(
                  hintText: 'Add a note...',
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.white.withOpacity(0.05) 
                      : Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
                maxLines: 3,
                maxLength: 200,
                onSaved: (val) => _notes = (val ?? '').trim(),
              ),
              const SizedBox(height: 48),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitData,
                      child: const Text('Save Transaction'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).brightness == Brightness.dark ? Colors.white60 : Colors.grey.shade700,
        ),
      ),
    );
  }

  void _showCategoryPicker() {
    final categories = _type == TransactionType.income 
        ? AppConstants.incomeCategories 
        : AppConstants.expenseCategories;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select Category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return InkWell(
                      onTap: () {
                        setState(() => _categoryId = cat.id);
                        Navigator.pop(context);
                      },
                      child: Column(
                        children: [
                          CircleAvatar(
                            backgroundColor: cat.color.withOpacity(0.1),
                            child: Icon(cat.icon, color: cat.color, size: 20),
                          ),
                          const SizedBox(height: 4),
                          Text(cat.name, style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTypeButton(String label, TransactionType type) {
    final isSelected = _type == type;
    return GestureDetector(
      onTap: () {
        if (isSelected) return;
        setState(() {
          _type = type;
          // Set default category for the new type
          _categoryId = type == TransactionType.income 
              ? AppConstants.incomeCategories.first.id 
              : AppConstants.expenseCategories.first.id;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? (type == TransactionType.expense ? const Color(0xFFFB923C) : const Color(0xFF8B5CF6)) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected ? [
            BoxShadow(
              color: (type == TransactionType.expense ? const Color(0xFFFB923C) : const Color(0xFF8B5CF6)).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
