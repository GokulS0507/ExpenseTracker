import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../constants/app_constants.dart';
import '../models/transaction.dart';
import 'package:fl_chart/fl_chart.dart';
import 'transactions_screen.dart';
import 'add_transaction_screen.dart';
import 'profile_screen.dart';
import '../widgets/glass_container.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _analyticsPeriod = 'Week';

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final settings = context.watch<SettingsProvider>();
    final currency = settings.currencySymbol;

    return Scaffold(
      extendBody: true,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20, 
          right: 20, 
          top: MediaQuery.of(context).padding.top + 10, 
          bottom: 120 // Increased for better floating bar spacing
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (c) => ProfileScreen()));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3), width: 1.5),
                    ),
                    child: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      radius: 18,
                      child: Icon(Icons.person, color: Theme.of(context).colorScheme.onPrimary, size: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Home',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildBalanceCard(context, expenseProvider, currency),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Recent Activity',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                  ),
                  TextButton(
                    onPressed: () {
                       Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const TransactionsScreen()),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text('See All', style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8), // Reduced space
            _buildTransactionList(context, expenseProvider, currency),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, ExpenseProvider provider, String currency) {
    final settings = context.read<SettingsProvider>();
    final isIOS26 = settings.currentThemeName == AppTheme.ios26;
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final balanceCardTextColor = isIOS26 
        ? (isDark ? Colors.white : Colors.black87)
        : Colors.white; // Non-iOS balance card is always dark themed by design

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Balance',
              style: TextStyle(color: balanceCardTextColor.withOpacity(0.6), fontSize: 14),
            ),
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AddTransactionScreen(),
                    fullscreenDialog: true,
                  ),
                );
              },
              icon: Icon(Icons.add_circle, color: balanceCardTextColor.withOpacity(0.6)),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '$currency${provider.totalBalance.toStringAsFixed(2)}',
          style: TextStyle(
            color: balanceCardTextColor,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Personal Account',
              style: TextStyle(color: balanceCardTextColor.withOpacity(0.5), fontSize: 16, letterSpacing: 1),
            ),
            Icon(Icons.account_balance_wallet, color: balanceCardTextColor.withOpacity(0.5), size: 24),
          ],
        ),
      ],
    );

    if (isIOS26) {
      return GlassContainer(
        width: double.infinity,
        height: 220,
        padding: const EdgeInsets.all(24),
        opacity: 0.2, // Higher visibility for balance card
        borderRadius: 32,
        child: content,
      );
    }

    return Container(
      width: double.infinity,
      height: 220,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: content,
    );
  }

  Widget _buildAnalyticsSection(BuildContext context, ExpenseProvider expenseProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Analytics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            PopupMenuButton<String>(
              onSelected: (String value) {
                setState(() {
                  _analyticsPeriod = value;
                });
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'Week',
                  child: Text('Week'),
                ),
                const PopupMenuItem<String>(
                  value: 'Month',
                  child: Text('Month'),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFB923C).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text(_analyticsPeriod, style: const TextStyle(color: Color(0xFFFB923C), fontWeight: FontWeight.bold, fontSize: 12)),
                    const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFFFB923C)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: 100,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: _analyticsPeriod == 'Week', // Hide labels if month to prevent clutter
                    getTitlesWidget: (value, meta) {
                      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                      if (value.toInt() >= 0 && value.toInt() < days.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(days[value.toInt()], style: const TextStyle(color: Colors.grey, fontSize: 10)),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(_analyticsPeriod == 'Week' ? 7 : 30, (index) {
                final now = DateTime.now();
                DateTime dayDate;
                if (_analyticsPeriod == 'Week') {
                  final firstDayOfWeek = now.subtract(Duration(days: now.weekday - 1));
                  dayDate = firstDayOfWeek.add(Duration(days: index));
                } else {
                  // Last 30 days
                  dayDate = now.subtract(Duration(days: 29 - index));
                }
                
                final dayTotal = expenseProvider.transactions
                    .where((t) => t.type == TransactionType.expense && 
                                 t.date.year == dayDate.year && 
                                 t.date.month == dayDate.month && 
                                 t.date.day == dayDate.day)
                    .fold(0.0, (sum, t) => sum + t.amount);
                
                double barHeight = dayTotal > 0 ? (dayTotal / 1000 * 100).clamp(5, 100) : 5;
                
                return _barGroup(context, index, barHeight, isSelected: dayDate.day == now.day);
              }),
            ),
          ),
        ),
      ],
    );
  }

  BarChartGroupData _barGroup(BuildContext context, int x, double y, {bool isSelected = false}) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isSelected 
              ? const Color(0xFF8B5CF6) 
              : (Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade200),
          width: 18,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  Widget _buildTransactionList(BuildContext context, ExpenseProvider provider, String currency) {
    final transactions = provider.transactions.take(3).toList();
    if (transactions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24.0),
          child: Text('No recent transaction', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    final isIOS26 = context.read<SettingsProvider>().currentThemeName == AppTheme.ios26;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final t = transactions[index];
        final category = AppConstants.allCategories.firstWhere((c) => c.id == t.categoryId, orElse: () => AppConstants.expenseCategories[0]);
        final isIncome = t.type == TransactionType.income;

        final itemContent = ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: category.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(category.icon, color: category.color, size: 24),
          ),
          title: Text(
            category.name,
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: 15,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          subtitle: Text(
            DateFormat('dd MMM, yyyy').format(t.date),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          trailing: Text(
            '${isIncome ? '+' : '-'}$currency${t.amount.toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isIncome ? Colors.green.shade600 : Colors.red.shade600,
            ),
          ),
        );

        if (isIOS26) {
          return GlassContainer(
            padding: const EdgeInsets.all(12),
            borderRadius: 20,
            opacity: 0.1,
            child: itemContent,
          );
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: itemContent,
        );
      },
    );
  }
}
