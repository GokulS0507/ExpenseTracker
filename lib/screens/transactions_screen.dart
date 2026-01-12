import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../constants/app_constants.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import '../widgets/glass_container.dart';
import '../theme/app_theme.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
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

    final dailyTransactions = expenseProvider.transactions.where((t) => 
      t.date.day == _selectedDate.day && 
      t.date.month == _selectedDate.month && 
      t.date.year == _selectedDate.year
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 16.0, bottom: 120.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateSelector(),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildBalanceBox(
                    'Total Income',
                    '$currency${expenseProvider.totalIncome.toStringAsFixed(0)}',
                    const [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildBalanceBox(
                    'Total Expense',
                    '$currency${expenseProvider.totalExpenses.toStringAsFixed(0)}',
                    const [Color(0xFFFB923C), Color(0xFFFDBA74)],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text(
              'Expenses',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildDailyTransactionList(context, dailyTransactions, currency),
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
                    color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected ? null : Border.all(color: Theme.of(context).dividerColor),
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
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.white,
                            shape: BoxShape.circle,
                          ),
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

  Widget _buildBalanceBox(String title, String amount, List<Color> boxGradient) {
    final isIOS26 = context.read<SettingsProvider>().currentThemeName == AppTheme.ios26;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxTextColor = isIOS26 ? (isDark ? Colors.white : Colors.black87) : Colors.white;

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center, // Centered for better iOS look
      children: [
        Text(title, style: TextStyle(color: boxTextColor.withOpacity(0.6), fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        Text(
          amount,
          style: TextStyle(color: boxTextColor, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: boxTextColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.account_balance_wallet, size: 13, color: boxTextColor.withOpacity(0.6)),
              const SizedBox(width: 6),
              Text('Primary', style: TextStyle(color: boxTextColor.withOpacity(0.7), fontSize: 11, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );

    if (isIOS26) {
      return GlassContainer(
        padding: const EdgeInsets.all(20),
        borderRadius: 24,
        opacity: 0.1,
        child: content,
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : null,
        gradient: isDark ? null : LinearGradient(colors: boxGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
      ),
      child: content,
    );
  }

  Widget _buildDailyTransactionList(BuildContext context, List<AppTransaction> transactions, String currency) {
    if (transactions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text('No transaction on this day', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    final expenseProvider = context.read<ExpenseProvider>();

    final isIOS26 = context.read<SettingsProvider>().currentThemeName == AppTheme.ios26;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        final t = transactions[index];
        final category = AppConstants.allCategories.firstWhere((c) => c.id == t.categoryId, orElse: () => AppConstants.expenseCategories[0]);
        final isIncome = t.type == TransactionType.income;
        
        final itemContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: category.color.withOpacity(0.1),
                  child: Icon(category.icon, color: category.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name, 
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        DateFormat('dd MMM, yyyy').format(t.date),
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${isIncome ? '+' : '-'}$currency${t.amount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 16, 
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            if (t.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 52),
                child: Text(
                  t.notes,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ),
            ],
            if (!isIOS26) const Divider(height: 32),
          ],
        );

        return Dismissible(
          key: Key(t.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete, color: Colors.red),
          ),
          confirmDismiss: (direction) async {
            return await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Transaction'),
                content: const Text('Are you sure you want to delete this transaction?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ) ?? false;
          },
          onDismissed: (direction) {
            expenseProvider.deleteTransaction(t.id);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Transaction deleted')),
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: isIOS26 ? 8 : 0),
            child: isIOS26 
              ? GlassContainer(
                  padding: const EdgeInsets.all(16),
                  borderRadius: 20,
                  opacity: 0.1,
                  child: itemContent,
                )
              : itemContent,
          ),
        );
      },
    );
  }
}
