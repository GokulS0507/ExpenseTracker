import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'transactions_screen.dart';
import 'charts_screen.dart';
import 'settings_screen.dart';
import 'add_transaction_screen.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import 'dart:ui';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const DashboardScreen(),
      const TransactionsScreen(),
      const SizedBox(), // Placeholder for Add button
      const ChartsScreen(),
      SettingsScreen(onBack: () => setState(() => _selectedIndex = 0)),
    ];
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      _showAddTransaction();
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showAddTransaction() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isIOS26 = settings.currentThemeName == AppTheme.ios26;

    return Scaffold(
      extendBody: true, // Allow body to flow behind the navigation bar
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: isIOS26 
        ? SafeArea(
            bottom: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 20, right: 20),
              child: GlassContainer(
                height: 70, // Slightly shorter for better iOS look
                borderRadius: 35,
                opacity: 0.1,
                blur: 20,
                child: _buildBottomNavigationBar(context),
              ),
            ),
          )
        : Container(
            decoration: BoxDecoration(
              color: (Theme.of(context).brightness == Brightness.dark 
                  ? const Color(0xFF1E293B) 
                  : Colors.white).withOpacity(0.95), // Slight transparency for the blur effect
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: _buildBottomNavigationBar(context),
          ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return NavigationBar(
      height: 70, // Matched with GlassContainer
      elevation: 0,
      backgroundColor: Colors.transparent,
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onItemTapped,
      indicatorColor: Colors.transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: [
        _buildNavDestination(Icons.home_filled, Icons.home_outlined, 'Home', 0),
        _buildNavDestination(Icons.credit_card, Icons.credit_card_outlined, 'Expense', 1),
        const NavigationDestination(
          icon: CircleAvatar(
            radius: 24, // Smaller circle for better alignment
            backgroundColor: Color(0xFFFB923C),
            child: Icon(Icons.add, color: Colors.white, size: 28),
          ),
          label: '',
        ),
        _buildNavDestination(Icons.calendar_month, Icons.calendar_month_outlined, 'Stats', 3),
        _buildNavDestination(Icons.settings, Icons.settings_outlined, 'Settings', 4),
      ],
    );
  }

  Widget _buildNavDestination(IconData selectedIcon, IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return NavigationDestination(
      icon: Icon(
        isSelected ? selectedIcon : icon,
        color: isSelected ? const Color(0xFFFB923C) : Colors.grey.shade400,
        size: 26,
      ),
      label: label,
    );
  }
}
