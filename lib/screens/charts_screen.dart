import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../constants/app_constants.dart';
import '../widgets/glass_container.dart';
import '../theme/app_theme.dart';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  DateTime _selectedDate = DateTime.now();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSelectedDate() {
    if (_scrollController.hasClients) {
      // Each item is 50 width + 12 margin (6+6) = 62 total
      final targetOffset = (_selectedDate.day - 1) * 62.0 - (MediaQuery.of(context).size.width / 2) + 31;
      _scrollController.animateTo(
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelectedDate());
  }

  int _daysInMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0).day;
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final settings = context.watch<SettingsProvider>();
    final currency = settings.currencySymbol;
    final isIOS26 = settings.currentThemeName == AppTheme.ios26;
    
    final filteredTransactions = expenseProvider.transactions.where((t) => 
      t.type == TransactionType.expense &&
      t.date.year == _selectedDate.year && 
      t.date.month == _selectedDate.month && 
      t.date.day == _selectedDate.day
    ).toList();

    double totalExpense = filteredTransactions.fold(0, (sum, t) => sum + t.amount);
    
    Map<String, double> categoryTotals = {};
    for (var cat in AppConstants.expenseCategories) {
      double catTotal = filteredTransactions
          .where((t) => t.categoryId == cat.id)
          .fold(0, (sum, t) => sum + t.amount);
      if (catTotal > 0) categoryTotals[cat.id] = catTotal;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Total Expenses'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 16.0, bottom: 120.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center, // Center align the contents
          children: [
            _buildDateSelector(),
            const SizedBox(height: 32),
            Column( // Align text section
              children: [
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface, 
                      fontSize: 16, 
                      fontFamily: 'Poppins'
                    ),
                    children: [
                       const TextSpan(text: 'You have Spent '),
                       TextSpan(
                        text: '$currency${totalExpense.toStringAsFixed(0)}',
                        style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                      ),
                       TextSpan(
                        text: '\non ${DateFormat('MMM dd, yyyy').format(_selectedDate)}.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        totalExpense > 0 ? 'Daily Analysis' : 'No Data', 
                        style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 40),
            Center(
              child: Column(
                children: [
                  const Text('Analytics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  isIOS26 
                    ? GlassContainer(
                        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                        borderRadius: 36,
                        opacity: 0.1,
                        child: _buildPieChart(categoryTotals, totalExpense, currency),
                      )
                    : _buildPieChart(categoryTotals, totalExpense, currency),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    final daysCount = _daysInMonth(_selectedDate);
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1, 1);
                });
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelectedDate());
              },
              icon: const Icon(Icons.chevron_left, size: 20),
            ),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                  WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelectedDate());
                }
              },
              child: Text(
                DateFormat('MMMM yyyy').format(_selectedDate),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
                });
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelectedDate());
              },
              icon: const Icon(Icons.chevron_right, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 80,
          child: ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            itemCount: daysCount,
            itemBuilder: (context, index) {
              final date = DateTime(_selectedDate.year, _selectedDate.month, index + 1);
              final isSelected = date.day == _selectedDate.day && 
                                date.month == _selectedDate.month && 
                                date.year == _selectedDate.year;
              
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedDate = date);
                  _scrollToSelectedDate();
                },
                child: Container(
                  width: 50,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFB923C) : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected ? null : Border.all(color: Colors.grey.withOpacity(0.1)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('E').format(date).toUpperCase().substring(0, 3),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        date.day.toString(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : (Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black87),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (isSelected) 
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<PieChartSectionData> _buildPieSections(Map<String, double> totals, double total) {
    if (total == 0) return [];
    return totals.entries.map((entry) {
      final category = AppConstants.allCategories.firstWhere((c) => c.id == entry.key);
      final percentage = (entry.value / total) * 100;
      return PieChartSectionData(
        color: category.color,
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 40,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  Widget _buildPieChart(Map<String, double> categoryTotals, double totalExpense, String currency) {
    return SizedBox(
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 4,
              centerSpaceRadius: 70,
              sections: _buildPieSections(categoryTotals, totalExpense),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                totalExpense > 0 
                  ? AppConstants.allCategories.firstWhere((c) => c.id == categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b).key).name 
                  : 'No Expense', 
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                '$currency${totalExpense.toStringAsFixed(0)}', 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
