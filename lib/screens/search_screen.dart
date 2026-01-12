import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../providers/expense_provider.dart';
import '../constants/app_constants.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _searchQuery = '';
  DateTime? _startDate;
  DateTime? _endDate;
  TransactionType? _selectedType;
  String? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final allTransactions = expenseProvider.transactions;

    final filteredTransactions = allTransactions.where((t) {
      final matchesSearch = t.notes.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            t.amount.toString().contains(_searchQuery);
      
      final matchesType = _selectedType == null || t.type == _selectedType;
      
      final matchesCategory = _selectedCategoryId == null || t.categoryId == _selectedCategoryId;
      
      final matchesDate = (_startDate == null || t.date.isAfter(_startDate!.subtract(const Duration(days: 1)))) &&
                          (_endDate == null || t.date.isBefore(_endDate!.add(const Duration(days: 1))));

      return matchesSearch && matchesType && matchesCategory && matchesDate;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).brightness == Brightness.dark ? Colors.black26 : Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search notes or amount...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Theme.of(context).scaffoldBackgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
                const SizedBox(height: 16),
                
                // Filters Row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Date Filter
                      FilterChip(
                        label: Text(_startDate == null ? 'Date Range' : '${DateFormat('MMM dd').format(_startDate!)} - ${DateFormat('MMM dd').format(_endDate ?? DateTime.now())}'),
                        selected: _startDate != null,
                        onSelected: (selected) async {
                          if (selected) {
                            final picked = await showDateRangePicker(
                              context: context,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                              initialDateRange: _startDate != null 
                                ? DateTimeRange(start: _startDate!, end: _endDate ?? _startDate!) 
                                : null,
                            );
                            if (picked != null) {
                              setState(() {
                                _startDate = picked.start;
                                _endDate = picked.end;
                              });
                            }
                          } else {
                            setState(() {
                              _startDate = null;
                              _endDate = null;
                            });
                          }
                        },
                      ),
                      const SizedBox(width: 8),

                      // Type Filter
                      FilterChip(
                        label: Text(_selectedType == null ? 'Type' : (_selectedType == TransactionType.income ? 'Income' : 'Expense')),
                        selected: _selectedType != null,
                        onSelected: (selected) {
                          if (!selected) {
                            setState(() => _selectedType = null);
                            return;
                          }
                          showModalBottomSheet(
                            context: context,
                            builder: (c) => Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(title: const Text('All'), onTap: () { setState(() => _selectedType = null); Navigator.pop(c); }),
                                ListTile(title: const Text('Income'), onTap: () { setState(() => _selectedType = TransactionType.income); Navigator.pop(c); }),
                                ListTile(title: const Text('Expense'), onTap: () { setState(() => _selectedType = TransactionType.expense); Navigator.pop(c); }),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),

                      // Category Filter
                      FilterChip(
                        label: Text(_selectedCategoryId == null ? 'Category' : AppConstants.allCategories.firstWhere((c) => c.id == _selectedCategoryId, orElse: () => AppConstants.expenseCategories[0]).name),
                        selected: _selectedCategoryId != null,
                        onSelected: (selected) {
                          if (!selected) {
                            setState(() => _selectedCategoryId = null);
                            return;
                          }
                          _showCategoryFilter();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Results List
          Expanded(
            child: filteredTransactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text('No matches found', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    itemCount: filteredTransactions.length,
                    separatorBuilder: (c, i) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final t = filteredTransactions[index];
                      final category = AppConstants.allCategories.firstWhere(
                        (c) => c.id == t.categoryId, 
                        orElse: () => AppConstants.expenseCategories[0]
                      );
                      final isIncome = t.type == TransactionType.income;
                      
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: category.color.withOpacity(0.1),
                            child: Icon(category.icon, color: category.color),
                          ),
                          title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(DateFormat('MMM dd, yyyy • hh:mm a').format(t.date), style: const TextStyle(fontSize: 12)),
                              if (t.notes.isNotEmpty) Text(t.notes, style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                            ],
                          ),
                          trailing: Text(
                            '${isIncome ? '+' : '-'}${t.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: isIncome ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showCategoryFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Filter by Category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.clear_all),
                      title: const Text('All Categories'),
                      onTap: () {
                        setState(() => _selectedCategoryId = null);
                        Navigator.pop(context);
                      },
                    ),
                    ...AppConstants.allCategories.map((cat) => ListTile(
                      leading: Icon(cat.icon, color: cat.color),
                      title: Text(cat.name),
                      onTap: () {
                        setState(() => _selectedCategoryId = cat.id);
                        Navigator.pop(context);
                      },
                    )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
